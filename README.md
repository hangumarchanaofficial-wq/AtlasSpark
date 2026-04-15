# Envision Marketing AI

Envision Marketing AI is an AI-assisted marketing decision platform for small businesses, solo founders, and lean marketing teams. The goal is to turn a basic business description into an evidence-backed marketing plan that can be acted on quickly, instead of relying on generic advice or disconnected tools.

The project brief describes five core outcomes:

- Collect live market signals from sources such as social platforms, Google Trends, and local marketplaces.
- Analyze the marketing funnel and identify weak stages.
- Generate recommendations for content, channels, captions, hashtags, and budget split.
- Optimize spend with budget-first and ROI-aware guidance.
- Learn from outcomes over time through action memory and feedback loops.

## Repository Structure

- `client/` - Next.js dashboard and user-facing UI.
- `server/` - API layer, domain services, models, and tests.
- `intelligence/` - Python ML, scraping, forecasting, RAG, and optimization pipelines.
- `docs/` - Architecture notes, setup guides, and competition materials.
- `infra/` - Docker, Kubernetes, monitoring, and deployment scripts.
- `shared/` - Shared code or contracts intended for reuse across services.
- `workers/` - Background workers and automation entry points.

## Product Areas

- Business setup and onboarding.
- Trend detection and market signal monitoring.
- Competitor analysis and content pattern review.
- Funnel diagnostics and stage-by-stage recommendations.
- Content generation for captions, hashtags, and post ideas.
- Budget allocation and ROI projection.
- Lead tracking, notifications, and action memory.
- Conversational AI support for marketing questions and guidance.

## Architecture

The repository is organized as a multi-service system:

- The client provides the dashboard experience, including overview, business, competitors, content, funnel, leads, budget, strategy, trends, and settings pages.
- The server exposes domain APIs for auth, business, budget, competitors, content, funnel, leads, predictions, strategy, trends, chat, notifications, and action memory.
- The intelligence service contains the heavier analytics and AI workflows: scraping, embeddings, RAG, trend classification, budget optimization, demand forecasting, competitor profiling, and learning loops.

The project brief and code layout indicate a stack centered on React/Next.js for the frontend, Python for AI and analytics, PostgreSQL for persistence, and automation for data collection and notifications.

## Current Status

This repository is currently scaffolded. The directory structure, service boundaries, and feature modules are in place, but many implementation files are still placeholders. The README reflects the intended product shape so future implementation can stay aligned with the original proposal.

## Reference Material

- Project brief: [docs/competition/phase1-proposal.pdf](docs/competition/phase1-proposal.pdf)
- Competition artifacts: `docs/competition/`
- Architecture notes: `docs/architecture/`
- Setup and contribution guides: `docs/guides/`
