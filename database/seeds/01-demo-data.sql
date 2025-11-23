-- ================================================================
-- ZORA Platform - Demo Data Seeds
-- ================================================================

-- Note: Demo organization already created in init schema

-- ================================================================
-- Demo Customers
-- ================================================================

-- Individual customers (B2C)
INSERT INTO customers (organization_id, customer_type, email, first_name, last_name, phone, language, currency, is_active, billing_address, tags)
VALUES
  ('00000000-0000-0000-0000-000000000001', 'individual', 'jean.dupont@example.fr', 'Jean', 'Dupont', '+33612345678', 'fr', 'EUR', true,
   '{"line1": "123 Rue de la Paix", "city": "Paris", "postalCode": "75001", "country": "FR"}', ARRAY['premium', 'early-adopter']),

  ('00000000-0000-0000-0000-000000000001', 'individual', 'sarah.martin@example.fr', 'Sarah', 'Martin', '+33623456789', 'fr', 'EUR', true,
   '{"line1": "456 Avenue des Champs", "city": "Lyon", "postalCode": "69001", "country": "FR"}', ARRAY['standard']),

  ('00000000-0000-0000-0000-000000000001', 'individual', 'ahmed.ben-ali@example.tn', 'Ahmed', 'Ben Ali', '+216 98765432', 'ar', 'TND', true,
   '{"line1": "789 Avenue Habib Bourguiba", "city": "Tunis", "postalCode": "1000", "country": "TN"}', ARRAY['startup']),

  ('00000000-0000-0000-0000-000000000001', 'individual', 'john.smith@example.com', 'John', 'Smith', '+1234567890', 'en', 'USD', true,
   '{"line1": "123 Main Street", "city": "New York", "state": "NY", "postalCode": "10001", "country": "US"}', ARRAY['enterprise']);

-- Company customers (B2B)
INSERT INTO customers (organization_id, customer_type, email, company_name, vat_number, tax_id, phone, language, currency, is_active, billing_address, segment, tags)
VALUES
  ('00000000-0000-0000-0000-000000000001', 'company', 'contact@acme-corp.fr', 'ACME Corporation France', 'FR12345678901', 'SIRET123', '+33145678901', 'fr', 'EUR', true,
   '{"line1": "10 Boulevard Haussmann", "city": "Paris", "postalCode": "75009", "country": "FR"}', 'enterprise', ARRAY['b2b', 'large-account']),

  ('00000000-0000-0000-0000-000000000001', 'company', 'billing@techstart-tunisia.tn', 'TechStart Tunisia', NULL, 'TN987654', '+216 71123456', 'fr', 'TND', true,
   '{"line1": "Centre Urbain Nord", "city": "Tunis", "postalCode": "1082", "country": "TN"}', 'startup', ARRAY['b2b', 'tech']),

  ('00000000-0000-0000-0000-000000000001', 'company', 'accounting@innovate-gmbh.de', 'Innovate GmbH', 'DE987654321', NULL, '+49301234567', 'de', 'EUR', true,
   '{"line1": "Unter den Linden 10", "city": "Berlin", "postalCode": "10117", "country": "DE"}', 'mid-market', ARRAY['b2b', 'saas']);

-- ================================================================
-- Demo Products
-- ================================================================

INSERT INTO products (organization_id, name, description, sku, product_type, category, is_active)
VALUES
  ('00000000-0000-0000-0000-000000000001', 'ZORA Basic', 'Basic subscription management platform', 'ZORA-BASIC', 'service', 'subscription-management', true),
  ('00000000-0000-0000-0000-000000000001', 'ZORA Professional', 'Professional subscription management with advanced features', 'ZORA-PRO', 'service', 'subscription-management', true),
  ('00000000-0000-0000-0000-000000000001', 'ZORA Enterprise', 'Enterprise-grade subscription management', 'ZORA-ENT', 'service', 'subscription-management', true),
  ('00000000-0000-0000-0000-000000000001', 'API Access', 'API access add-on', 'ZORA-API', 'service', 'add-on', true),
  ('00000000-0000-0000-0000-000000000001', 'Premium Support', '24/7 premium support', 'ZORA-SUPPORT', 'service', 'add-on', true);

-- ================================================================
-- Demo Plans
-- ================================================================

-- Basic Plan (Monthly)
INSERT INTO plans (organization_id, product_id, name, description, billing_cycle, trial_period_days, pricing_model, currency, is_active, is_public, features, limits)
SELECT
  '00000000-0000-0000-0000-000000000001',
  id,
  'Basic Monthly',
  'Perfect for small businesses getting started',
  'monthly',
  14,
  'flat_rate',
  'EUR',
  true,
  true,
  '[
    {"name": "Monthly billing", "enabled": true},
    {"name": "Up to 100 customers", "enabled": true},
    {"name": "Email support", "enabled": true},
    {"name": "Basic reporting", "enabled": true}
  ]'::jsonb,
  '{"customers": 100, "api_calls": 1000}'::jsonb
FROM products WHERE sku = 'ZORA-BASIC';

-- Professional Plan (Monthly)
INSERT INTO plans (organization_id, product_id, name, description, billing_cycle, trial_period_days, pricing_model, currency, is_active, is_public, features, limits)
SELECT
  '00000000-0000-0000-0000-000000000001',
  id,
  'Professional Monthly',
  'For growing businesses with advanced needs',
  'monthly',
  30,
  'per_unit',
  'EUR',
  true,
  true,
  '[
    {"name": "Monthly billing", "enabled": true},
    {"name": "Unlimited customers", "enabled": true},
    {"name": "Priority support", "enabled": true},
    {"name": "Advanced reporting", "enabled": true},
    {"name": "Custom branding", "enabled": true},
    {"name": "API access", "enabled": true}
  ]'::jsonb,
  '{"api_calls": 10000}'::jsonb
FROM products WHERE sku = 'ZORA-PRO';

-- Enterprise Plan (Annual)
INSERT INTO plans (organization_id, product_id, name, description, billing_cycle, trial_period_days, pricing_model, currency, is_active, is_public, features, limits)
SELECT
  '00000000-0000-0000-0000-000000000001',
  id,
  'Enterprise Annual',
  'For large organizations with complex requirements',
  'annual',
  30,
  'flat_rate',
  'EUR',
  true,
  false,
  '[
    {"name": "Annual billing", "enabled": true},
    {"name": "Unlimited everything", "enabled": true},
    {"name": "24/7 dedicated support", "enabled": true},
    {"name": "White-label", "enabled": true},
    {"name": "Custom integrations", "enabled": true},
    {"name": "SLA guarantee", "enabled": true}
  ]'::jsonb,
  '{}'::jsonb
FROM products WHERE sku = 'ZORA-ENT';

-- ================================================================
-- Demo Pricing Tiers (for per-unit pricing)
-- ================================================================

-- Professional Plan Tiered Pricing
INSERT INTO plan_pricing_tiers (plan_id, tier_order, min_quantity, max_quantity, unit_price, flat_fee)
SELECT
  id,
  1,
  1,
  10,
  49.00,
  0
FROM plans WHERE name = 'Professional Monthly';

INSERT INTO plan_pricing_tiers (plan_id, tier_order, min_quantity, max_quantity, unit_price, flat_fee)
SELECT
  id,
  2,
  11,
  50,
  39.00,
  0
FROM plans WHERE name = 'Professional Monthly';

INSERT INTO plan_pricing_tiers (plan_id, tier_order, min_quantity, max_quantity, unit_price, flat_fee)
SELECT
  id,
  3,
  51,
  NULL,
  29.00,
  0
FROM plans WHERE name = 'Professional Monthly';

-- ================================================================
-- Demo Subscriptions
-- ================================================================

-- Active subscriptions
INSERT INTO subscriptions (organization_id, customer_id, plan_id, status, start_date, current_period_start, current_period_end, billing_cycle, currency, quantity, auto_renew)
SELECT
  '00000000-0000-0000-0000-000000000001',
  c.id,
  p.id,
  'active',
  CURRENT_DATE - INTERVAL '30 days',
  CURRENT_DATE,
  CURRENT_DATE + INTERVAL '30 days',
  'monthly',
  'EUR',
  1,
  true
FROM customers c
CROSS JOIN plans p
WHERE c.email = 'jean.dupont@example.fr'
  AND p.name = 'Basic Monthly'
LIMIT 1;

INSERT INTO subscriptions (organization_id, customer_id, plan_id, status, start_date, current_period_start, current_period_end, billing_cycle, currency, quantity, auto_renew)
SELECT
  '00000000-0000-0000-0000-000000000001',
  c.id,
  p.id,
  'active',
  CURRENT_DATE - INTERVAL '60 days',
  CURRENT_DATE - INTERVAL '30 days',
  CURRENT_DATE,
  'monthly',
  'EUR',
  5,
  true
FROM customers c
CROSS JOIN plans p
WHERE c.email = 'contact@acme-corp.fr'
  AND p.name = 'Professional Monthly'
LIMIT 1;

-- Trial subscription
INSERT INTO subscriptions (organization_id, customer_id, plan_id, status, trial_start_date, trial_end_date, start_date, current_period_start, current_period_end, billing_cycle, currency, quantity, auto_renew)
SELECT
  '00000000-0000-0000-0000-000000000001',
  c.id,
  p.id,
  'active',
  CURRENT_DATE,
  CURRENT_DATE + INTERVAL '14 days',
  CURRENT_DATE,
  CURRENT_DATE,
  CURRENT_DATE + INTERVAL '14 days',
  'monthly',
  'EUR',
  1,
  true
FROM customers c
CROSS JOIN plans p
WHERE c.email = 'sarah.martin@example.fr'
  AND p.name = 'Basic Monthly'
LIMIT 1;

-- Cancelled subscription
INSERT INTO subscriptions (organization_id, customer_id, plan_id, status, start_date, current_period_start, current_period_end, cancelled_at, cancellation_reason, billing_cycle, currency, quantity, auto_renew, cancel_at_period_end)
SELECT
  '00000000-0000-0000-0000-000000000001',
  c.id,
  p.id,
  'active',
  CURRENT_DATE - INTERVAL '90 days',
  CURRENT_DATE - INTERVAL '30 days',
  CURRENT_DATE,
  CURRENT_DATE - INTERVAL '15 days',
  'Switching to competitor',
  'monthly',
  'EUR',
  1,
  false,
  true
FROM customers c
CROSS JOIN plans p
WHERE c.email = 'john.smith@example.com'
  AND p.name = 'Professional Monthly'
LIMIT 1;

-- ================================================================
-- Demo Invoices
-- ================================================================

-- Generate some demo invoices
INSERT INTO invoices (organization_id, customer_id, subscription_id, invoice_number, status, currency, subtotal, tax_amount, total, amount_paid, amount_due, invoice_date, due_date, paid_at, period_start, period_end)
SELECT
  s.organization_id,
  s.customer_id,
  s.id,
  'INV-2024-' || LPAD((ROW_NUMBER() OVER ())::text, 6, '0'),
  'paid',
  s.currency,
  49.00,
  9.31, -- 19% VAT
  58.31,
  58.31,
  0,
  CURRENT_DATE - INTERVAL '30 days',
  CURRENT_DATE - INTERVAL '15 days',
  CURRENT_DATE - INTERVAL '25 days',
  CURRENT_DATE - INTERVAL '60 days',
  CURRENT_DATE - INTERVAL '30 days'
FROM subscriptions s
WHERE s.status = 'active'
LIMIT 5;

-- Open invoice (unpaid)
INSERT INTO invoices (organization_id, customer_id, subscription_id, invoice_number, status, currency, subtotal, tax_amount, total, amount_paid, amount_due, invoice_date, due_date, period_start, period_end)
SELECT
  s.organization_id,
  s.customer_id,
  s.id,
  'INV-2024-' || LPAD((COUNT(*) OVER () + 1)::text, 6, '0'),
  'open',
  s.currency,
  49.00,
  9.31,
  58.31,
  0,
  58.31,
  CURRENT_DATE,
  CURRENT_DATE + INTERVAL '15 days',
  CURRENT_DATE - INTERVAL '30 days',
  CURRENT_DATE
FROM subscriptions s
WHERE s.status = 'active'
LIMIT 1;

-- ================================================================
-- Demo Invoice Items
-- ================================================================

INSERT INTO invoice_items (invoice_id, description, quantity, unit_price, amount, tax_rate, tax_amount, period_start, period_end)
SELECT
  i.id,
  'Subscription: Basic Monthly',
  1,
  49.00,
  49.00,
  19.00,
  9.31,
  i.period_start,
  i.period_end
FROM invoices i
WHERE i.status IN ('paid', 'open');

-- ================================================================
-- Demo Coupons
-- ================================================================

INSERT INTO coupons (organization_id, code, name, discount_type, discount_value, currency, duration, duration_in_months, max_redemptions, redemptions_count, valid_from, valid_until, is_active)
VALUES
  ('00000000-0000-0000-0000-000000000001', 'WELCOME20', '20% off first month', 'percentage', 20.00, NULL, 'once', NULL, NULL, 5, CURRENT_DATE - INTERVAL '30 days', CURRENT_DATE + INTERVAL '60 days', true),
  ('00000000-0000-0000-0000-000000000001', 'ANNUAL50', '50 EUR off annual plans', 'fixed_amount', 50.00, 'EUR', 'once', NULL, 100, 23, CURRENT_DATE - INTERVAL '15 days', CURRENT_DATE + INTERVAL '345 days', true),
  ('00000000-0000-0000-0000-000000000001', 'EARLYBIRD', 'Early adopter 30% off', 'percentage', 30.00, NULL, 'forever', NULL, 50, 42, CURRENT_DATE - INTERVAL '90 days', CURRENT_DATE + INTERVAL '30 days', true);

-- ================================================================
-- Summary
-- ================================================================

DO $$
DECLARE
  customer_count INTEGER;
  product_count INTEGER;
  plan_count INTEGER;
  subscription_count INTEGER;
  invoice_count INTEGER;
BEGIN
  SELECT COUNT(*) INTO customer_count FROM customers WHERE organization_id = '00000000-0000-0000-0000-000000000001';
  SELECT COUNT(*) INTO product_count FROM products WHERE organization_id = '00000000-0000-0000-0000-000000000001';
  SELECT COUNT(*) INTO plan_count FROM plans WHERE organization_id = '00000000-0000-0000-0000-000000000001';
  SELECT COUNT(*) INTO subscription_count FROM subscriptions WHERE organization_id = '00000000-0000-0000-0000-000000000001';
  SELECT COUNT(*) INTO invoice_count FROM invoices WHERE organization_id = '00000000-0000-0000-0000-000000000001';

  RAISE NOTICE '========================================';
  RAISE NOTICE 'Demo Data Seeding Complete!';
  RAISE NOTICE '========================================';
  RAISE NOTICE 'Customers: %', customer_count;
  RAISE NOTICE 'Products: %', product_count;
  RAISE NOTICE 'Plans: %', plan_count;
  RAISE NOTICE 'Subscriptions: %', subscription_count;
  RAISE NOTICE 'Invoices: %', invoice_count;
  RAISE NOTICE '========================================';
END $$;
