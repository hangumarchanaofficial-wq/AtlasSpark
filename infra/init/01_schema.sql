-- infra/init/01_schema.sql
-- AtlasSpark Core Database Schema
-- Phase A: Foundation Tables

-- Enable UUID generation
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================
-- USERS TABLE
-- Core authentication identity for every account
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email           VARCHAR(255) NOT NULL UNIQUE,
    password_hash   VARCHAR(255) NOT NULL,
    full_name       VARCHAR(255) NOT NULL,
    role            VARCHAR(50)  NOT NULL DEFAULT 'owner'
                    CHECK (role IN ('owner', 'marketer', 'admin')),
    is_verified     BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- BUSINESSES TABLE
-- The central context object — every other feature references this
-- ============================================================
CREATE TABLE IF NOT EXISTS businesses (
    id                  UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id             UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,

    -- Core business identity
    business_name       VARCHAR(255) NOT NULL,
    description         TEXT         NOT NULL,
    industry            VARCHAR(100) NOT NULL,

    -- Product / service detail
    product_service     TEXT         NOT NULL,

    -- Audience & location
    target_audience     TEXT         NOT NULL,
    location            VARCHAR(255) NOT NULL,
    geo_radius_km       INTEGER      DEFAULT 50,

    -- Brand
    brand_style         VARCHAR(100) DEFAULT 'neutral'
                        CHECK (brand_style IN ('professional', 'playful', 'bold', 'minimal', 'neutral')),
    brand_keywords      TEXT[],            -- e.g. ARRAY['fresh', 'modern', 'local']

    -- Budget
    monthly_budget      NUMERIC(12, 2) NOT NULL CHECK (monthly_budget >= 0),
    currency            VARCHAR(10)    NOT NULL DEFAULT 'USD',

    -- Status
    is_active           BOOLEAN        NOT NULL DEFAULT TRUE,

    created_at          TIMESTAMPTZ    NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMPTZ    NOT NULL DEFAULT NOW()
);

-- ============================================================
-- ACTION MEMORY TABLE
-- Stores every marketing decision made + its outcome
-- This is the foundation of the learning loop
-- ============================================================
CREATE TABLE IF NOT EXISTS action_memory (
    id              UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    business_id     UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,

    -- What action was taken
    action_type     VARCHAR(100) NOT NULL
                    CHECK (action_type IN (
                        'post', 'ad', 'caption', 'hashtag_set',
                        'budget_allocation', 'channel_switch', 'campaign_launch'
                    )),
    action_data     JSONB        NOT NULL,   -- Full detail of the action taken
    channel         VARCHAR(100),            -- e.g. 'instagram', 'google_ads', 'tiktok'
    funnel_stage    VARCHAR(50)
                    CHECK (funnel_stage IN (
                        'awareness', 'interest', 'consideration',
                        'conversion', 'retention', 'advocacy'
                    )),

    -- What happened after
    outcome_data    JSONB,                   -- engagement, clicks, conversions etc.
    outcome_score   NUMERIC(5, 2),           -- normalised score 0-100 for ML use
    was_successful  BOOLEAN,

    -- When
    action_taken_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    outcome_at      TIMESTAMPTZ,

    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- REFRESH TOKENS TABLE
-- Tracks issued refresh tokens for secure session management
-- ============================================================
CREATE TABLE IF NOT EXISTS refresh_tokens (
    id          UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id     UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token       VARCHAR(512) NOT NULL UNIQUE,
    expires_at  TIMESTAMPTZ  NOT NULL,
    revoked     BOOLEAN      NOT NULL DEFAULT FALSE,
    created_at  TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

-- ============================================================
-- INDEXES
-- Optimise the most common query patterns
-- ============================================================

-- Users
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);

-- Businesses
CREATE INDEX IF NOT EXISTS idx_businesses_user_id    ON businesses(user_id);
CREATE INDEX IF NOT EXISTS idx_businesses_industry   ON businesses(industry);
CREATE INDEX IF NOT EXISTS idx_businesses_location   ON businesses(location);

-- Action memory
CREATE INDEX IF NOT EXISTS idx_action_memory_business_id    ON action_memory(business_id);
CREATE INDEX IF NOT EXISTS idx_action_memory_action_type    ON action_memory(action_type);
CREATE INDEX IF NOT EXISTS idx_action_memory_funnel_stage   ON action_memory(funnel_stage);
CREATE INDEX IF NOT EXISTS idx_action_memory_channel        ON action_memory(channel);
CREATE INDEX IF NOT EXISTS idx_action_memory_action_taken   ON action_memory(action_taken_at DESC);

-- Refresh tokens
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX IF NOT EXISTS idx_refresh_tokens_token   ON refresh_tokens(token);

-- ============================================================
-- AUTO-UPDATE updated_at TRIGGER
-- Automatically updates the updated_at column on any row change
-- ============================================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;

$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trg_businesses_updated_at
    BEFORE UPDATE ON businesses
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
