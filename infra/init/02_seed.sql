-- infra/init/02_seed.sql
-- Development seed data only — do NOT run in production

-- Test user (password is "password123" — hashed with bcrypt cost 10)
INSERT INTO users (id, email, password_hash, full_name, role, is_verified)
VALUES (
    'a1b2c3d4-0000-0000-0000-000000000001',
    'dev@atlasspark.com',
    '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
    'Dev User',
    'owner',
    TRUE
)
ON CONFLICT (email) DO NOTHING;

-- Test business linked to the dev user
INSERT INTO businesses (
    id, user_id, business_name, description, industry,
    product_service, target_audience, location, monthly_budget, currency
)
VALUES (
    'b1b2c3d4-0000-0000-0000-000000000001',
    'a1b2c3d4-0000-0000-0000-000000000001',
    'The Spice Garden',
    'A local Sri Lankan restaurant offering authentic dinner delivery',
    'food_beverage',
    'Dinner delivery service with traditional Sri Lankan cuisine',
    'Young professionals aged 22-35 in Colombo',
    'Colombo, Sri Lanka',
    500.00,
    'USD'
)
ON CONFLICT DO NOTHING;
