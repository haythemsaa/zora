-- ================================================================
-- ZORA Platform - Database Schema
-- Subscription and Billing Management System
-- PostgreSQL 15+
-- ================================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Enable pg_trgm for text search
CREATE EXTENSION IF NOT EXISTS "pg_trgm";

-- ================================================================
-- ENUMS
-- ================================================================

-- Subscription status
CREATE TYPE subscription_status AS ENUM (
  'draft',
  'active',
  'suspended',
  'cancelled',
  'expired',
  'pending'
);

-- Billing cycle
CREATE TYPE billing_cycle AS ENUM (
  'monthly',
  'quarterly',
  'semiannual',
  'annual',
  'biennial',
  'custom'
);

-- Invoice status
CREATE TYPE invoice_status AS ENUM (
  'draft',
  'open',
  'paid',
  'void',
  'uncollectible',
  'partial'
);

-- Payment status
CREATE TYPE payment_status AS ENUM (
  'pending',
  'processing',
  'succeeded',
  'failed',
  'refunded',
  'cancelled'
);

-- Payment method type
CREATE TYPE payment_method_type AS ENUM (
  'card',
  'sepa_debit',
  'bank_transfer',
  'paypal',
  'flouci',
  'd17',
  'clictopay',
  'wallet'
);

-- Pricing model
CREATE TYPE pricing_model AS ENUM (
  'flat_rate',
  'per_unit',
  'tiered',
  'volume',
  'stairstep',
  'usage_based',
  'hybrid'
);

-- Currency
CREATE TYPE currency_code AS ENUM (
  'EUR',
  'TND',
  'USD',
  'GBP',
  'CHF'
);

-- Tax type
CREATE TYPE tax_type AS ENUM (
  'vat',
  'sales_tax',
  'gst',
  'other'
);

-- ================================================================
-- ORGANIZATIONS (Multi-tenancy)
-- ================================================================

CREATE TABLE organizations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name VARCHAR(255) NOT NULL,
  slug VARCHAR(100) UNIQUE NOT NULL,
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(50),
  website VARCHAR(255),

  -- Address
  address_line1 VARCHAR(255),
  address_line2 VARCHAR(255),
  city VARCHAR(100),
  state VARCHAR(100),
  postal_code VARCHAR(20),
  country VARCHAR(2), -- ISO 3166-1 alpha-2

  -- Tax info
  vat_number VARCHAR(50),
  tax_id VARCHAR(50),

  -- Settings
  default_currency currency_code DEFAULT 'EUR',
  default_language VARCHAR(5) DEFAULT 'en',
  timezone VARCHAR(50) DEFAULT 'Europe/Paris',

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Status
  is_active BOOLEAN DEFAULT true,

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);

CREATE INDEX idx_organizations_slug ON organizations(slug);
CREATE INDEX idx_organizations_is_active ON organizations(is_active);

-- ================================================================
-- USERS
-- ================================================================

CREATE TABLE users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID REFERENCES organizations(id) ON DELETE CASCADE,

  -- Authentication
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255),

  -- Profile
  first_name VARCHAR(100),
  last_name VARCHAR(100),
  phone VARCHAR(50),
  avatar_url VARCHAR(500),

  -- Preferences
  language VARCHAR(5) DEFAULT 'en',
  timezone VARCHAR(50),

  -- Role and permissions
  role VARCHAR(50) DEFAULT 'user', -- admin, user, viewer
  permissions JSONB DEFAULT '[]',

  -- Status
  is_active BOOLEAN DEFAULT true,
  is_email_verified BOOLEAN DEFAULT false,
  email_verified_at TIMESTAMP,

  -- Two-factor auth
  two_factor_enabled BOOLEAN DEFAULT false,
  two_factor_secret VARCHAR(255),

  -- Last login
  last_login_at TIMESTAMP,
  last_login_ip VARCHAR(45),

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_organization_id ON users(organization_id);
CREATE INDEX idx_users_is_active ON users(is_active);

-- ================================================================
-- CUSTOMERS
-- ================================================================

CREATE TABLE customers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,

  -- Customer info
  customer_type VARCHAR(20) DEFAULT 'individual', -- individual, company
  email VARCHAR(255) NOT NULL,
  phone VARCHAR(50),

  -- Individual
  first_name VARCHAR(100),
  last_name VARCHAR(100),

  -- Company
  company_name VARCHAR(255),
  vat_number VARCHAR(50),
  tax_id VARCHAR(50),

  -- Address
  billing_address JSONB,
  shipping_address JSONB,

  -- Preferences
  language VARCHAR(5) DEFAULT 'en',
  currency currency_code DEFAULT 'EUR',

  -- Segmentation
  tags TEXT[],
  segment VARCHAR(100),

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Status
  is_active BOOLEAN DEFAULT true,

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);

CREATE INDEX idx_customers_organization_id ON customers(organization_id);
CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_customers_is_active ON customers(is_active);
CREATE INDEX idx_customers_tags ON customers USING GIN(tags);

-- ================================================================
-- PRODUCTS
-- ================================================================

CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,

  -- Product info
  name VARCHAR(255) NOT NULL,
  description TEXT,
  sku VARCHAR(100),

  -- Type
  product_type VARCHAR(50) DEFAULT 'service', -- service, digital, physical

  -- Categorization
  category VARCHAR(100),
  tags TEXT[],

  -- Status
  is_active BOOLEAN DEFAULT true,

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);

CREATE INDEX idx_products_organization_id ON products(organization_id);
CREATE INDEX idx_products_sku ON products(sku);
CREATE INDEX idx_products_is_active ON products(is_active);

-- ================================================================
-- PLANS
-- ================================================================

CREATE TABLE plans (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  product_id UUID REFERENCES products(id) ON DELETE SET NULL,

  -- Plan info
  name VARCHAR(255) NOT NULL,
  description TEXT,

  -- Billing
  billing_cycle billing_cycle DEFAULT 'monthly',
  trial_period_days INTEGER DEFAULT 0,

  -- Pricing
  pricing_model pricing_model DEFAULT 'flat_rate',
  currency currency_code DEFAULT 'EUR',

  -- Features
  features JSONB DEFAULT '[]',
  limits JSONB DEFAULT '{}',

  -- Status
  is_active BOOLEAN DEFAULT true,
  is_public BOOLEAN DEFAULT true,

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);

CREATE INDEX idx_plans_organization_id ON plans(organization_id);
CREATE INDEX idx_plans_product_id ON plans(product_id);
CREATE INDEX idx_plans_is_active ON plans(is_active);

-- ================================================================
-- PLAN PRICING TIERS
-- ================================================================

CREATE TABLE plan_pricing_tiers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  plan_id UUID NOT NULL REFERENCES plans(id) ON DELETE CASCADE,

  -- Tier info
  tier_order INTEGER NOT NULL,

  -- Range
  min_quantity INTEGER,
  max_quantity INTEGER, -- NULL for unlimited

  -- Pricing
  unit_price DECIMAL(19, 4) NOT NULL,
  flat_fee DECIMAL(19, 4) DEFAULT 0,

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_plan_pricing_tiers_plan_id ON plan_pricing_tiers(plan_id);

-- ================================================================
-- SUBSCRIPTIONS
-- ================================================================

CREATE TABLE subscriptions (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  plan_id UUID REFERENCES plans(id) ON DELETE SET NULL,

  -- Subscription info
  status subscription_status DEFAULT 'draft',

  -- Dates
  trial_start_date DATE,
  trial_end_date DATE,
  start_date DATE NOT NULL,
  end_date DATE,
  current_period_start DATE,
  current_period_end DATE,

  -- Billing
  billing_cycle billing_cycle DEFAULT 'monthly',
  billing_day INTEGER, -- Day of month for billing

  -- Pricing
  currency currency_code DEFAULT 'EUR',
  quantity INTEGER DEFAULT 1,

  -- Renewal
  auto_renew BOOLEAN DEFAULT true,
  cancel_at_period_end BOOLEAN DEFAULT false,
  cancelled_at TIMESTAMP,
  cancellation_reason TEXT,

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);

CREATE INDEX idx_subscriptions_organization_id ON subscriptions(organization_id);
CREATE INDEX idx_subscriptions_customer_id ON subscriptions(customer_id);
CREATE INDEX idx_subscriptions_plan_id ON subscriptions(plan_id);
CREATE INDEX idx_subscriptions_status ON subscriptions(status);
CREATE INDEX idx_subscriptions_current_period_end ON subscriptions(current_period_end);

-- ================================================================
-- SUBSCRIPTION ITEMS (Add-ons)
-- ================================================================

CREATE TABLE subscription_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  subscription_id UUID NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE,
  plan_id UUID REFERENCES plans(id) ON DELETE SET NULL,

  -- Item info
  description VARCHAR(500),
  quantity INTEGER DEFAULT 1,

  -- Pricing
  unit_price DECIMAL(19, 4),

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_subscription_items_subscription_id ON subscription_items(subscription_id);

-- ================================================================
-- INVOICES
-- ================================================================

CREATE TABLE invoices (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  subscription_id UUID REFERENCES subscriptions(id) ON DELETE SET NULL,

  -- Invoice info
  invoice_number VARCHAR(100) UNIQUE NOT NULL,
  status invoice_status DEFAULT 'draft',

  -- Amounts
  currency currency_code DEFAULT 'EUR',
  subtotal DECIMAL(19, 4) NOT NULL DEFAULT 0,
  tax_amount DECIMAL(19, 4) DEFAULT 0,
  discount_amount DECIMAL(19, 4) DEFAULT 0,
  total DECIMAL(19, 4) NOT NULL DEFAULT 0,
  amount_paid DECIMAL(19, 4) DEFAULT 0,
  amount_due DECIMAL(19, 4) DEFAULT 0,

  -- Dates
  invoice_date DATE NOT NULL,
  due_date DATE,
  paid_at TIMESTAMP,

  -- Period
  period_start DATE,
  period_end DATE,

  -- Payment terms
  payment_terms VARCHAR(100),
  notes TEXT,

  -- PDF
  pdf_url VARCHAR(500),

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);

CREATE INDEX idx_invoices_organization_id ON invoices(organization_id);
CREATE INDEX idx_invoices_customer_id ON invoices(customer_id);
CREATE INDEX idx_invoices_subscription_id ON invoices(subscription_id);
CREATE INDEX idx_invoices_status ON invoices(status);
CREATE INDEX idx_invoices_invoice_number ON invoices(invoice_number);
CREATE INDEX idx_invoices_due_date ON invoices(due_date);

-- ================================================================
-- INVOICE ITEMS
-- ================================================================

CREATE TABLE invoice_items (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  invoice_id UUID NOT NULL REFERENCES invoices(id) ON DELETE CASCADE,
  subscription_item_id UUID REFERENCES subscription_items(id) ON DELETE SET NULL,

  -- Item info
  description VARCHAR(500) NOT NULL,
  quantity DECIMAL(19, 4) DEFAULT 1,
  unit_price DECIMAL(19, 4) NOT NULL,

  -- Amounts
  amount DECIMAL(19, 4) NOT NULL,
  tax_rate DECIMAL(5, 2) DEFAULT 0,
  tax_amount DECIMAL(19, 4) DEFAULT 0,

  -- Period (for subscription items)
  period_start DATE,
  period_end DATE,

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_invoice_items_invoice_id ON invoice_items(invoice_id);

-- ================================================================
-- PAYMENT METHODS
-- ================================================================

CREATE TABLE payment_methods (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,

  -- Method info
  type payment_method_type NOT NULL,

  -- Card info
  card_brand VARCHAR(50),
  card_last4 VARCHAR(4),
  card_exp_month INTEGER,
  card_exp_year INTEGER,

  -- Bank account
  bank_name VARCHAR(255),
  account_last4 VARCHAR(4),

  -- External provider
  provider VARCHAR(50), -- stripe, paypal, flouci, etc.
  provider_payment_method_id VARCHAR(255),

  -- Status
  is_default BOOLEAN DEFAULT false,
  is_active BOOLEAN DEFAULT true,

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);

CREATE INDEX idx_payment_methods_customer_id ON payment_methods(customer_id);
CREATE INDEX idx_payment_methods_is_default ON payment_methods(is_default);

-- ================================================================
-- PAYMENTS
-- ================================================================

CREATE TABLE payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  invoice_id UUID REFERENCES invoices(id) ON DELETE SET NULL,
  payment_method_id UUID REFERENCES payment_methods(id) ON DELETE SET NULL,

  -- Payment info
  status payment_status DEFAULT 'pending',

  -- Amounts
  currency currency_code DEFAULT 'EUR',
  amount DECIMAL(19, 4) NOT NULL,
  fee DECIMAL(19, 4) DEFAULT 0,
  net_amount DECIMAL(19, 4),

  -- Provider
  provider VARCHAR(50),
  provider_transaction_id VARCHAR(255),

  -- Failure
  failure_code VARCHAR(100),
  failure_message TEXT,

  -- Refund
  refunded BOOLEAN DEFAULT false,
  refunded_amount DECIMAL(19, 4) DEFAULT 0,
  refunded_at TIMESTAMP,

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_payments_organization_id ON payments(organization_id);
CREATE INDEX idx_payments_customer_id ON payments(customer_id);
CREATE INDEX idx_payments_invoice_id ON payments(invoice_id);
CREATE INDEX idx_payments_status ON payments(status);
CREATE INDEX idx_payments_provider_transaction_id ON payments(provider_transaction_id);

-- ================================================================
-- USAGE RECORDS (For metered billing)
-- ================================================================

CREATE TABLE usage_records (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
  subscription_id UUID NOT NULL REFERENCES subscriptions(id) ON DELETE CASCADE,

  -- Usage info
  metric_name VARCHAR(100) NOT NULL,
  quantity DECIMAL(19, 4) NOT NULL,

  -- Timestamp
  timestamp TIMESTAMP NOT NULL,

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Created
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_usage_records_subscription_id ON usage_records(subscription_id);
CREATE INDEX idx_usage_records_timestamp ON usage_records(timestamp);
CREATE INDEX idx_usage_records_metric_name ON usage_records(metric_name);

-- ================================================================
-- COUPONS & DISCOUNTS
-- ================================================================

CREATE TABLE coupons (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,

  -- Coupon info
  code VARCHAR(100) UNIQUE NOT NULL,
  name VARCHAR(255),

  -- Discount
  discount_type VARCHAR(20) NOT NULL, -- percentage, fixed_amount
  discount_value DECIMAL(19, 4) NOT NULL,
  currency currency_code,

  -- Duration
  duration VARCHAR(20) DEFAULT 'once', -- once, repeating, forever
  duration_in_months INTEGER,

  -- Limits
  max_redemptions INTEGER,
  redemptions_count INTEGER DEFAULT 0,

  -- Validity
  valid_from TIMESTAMP,
  valid_until TIMESTAMP,

  -- Status
  is_active BOOLEAN DEFAULT true,

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);

CREATE INDEX idx_coupons_code ON coupons(code);
CREATE INDEX idx_coupons_is_active ON coupons(is_active);

-- ================================================================
-- WEBHOOKS
-- ================================================================

CREATE TABLE webhooks (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,

  -- Webhook info
  url VARCHAR(500) NOT NULL,
  description VARCHAR(500),

  -- Events
  events TEXT[] NOT NULL,

  -- Status
  is_active BOOLEAN DEFAULT true,

  -- Secret
  signing_secret VARCHAR(255),

  -- Metadata
  metadata JSONB DEFAULT '{}',

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  deleted_at TIMESTAMP
);

CREATE INDEX idx_webhooks_organization_id ON webhooks(organization_id);
CREATE INDEX idx_webhooks_is_active ON webhooks(is_active);

-- ================================================================
-- WEBHOOK DELIVERIES
-- ================================================================

CREATE TABLE webhook_deliveries (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  webhook_id UUID NOT NULL REFERENCES webhooks(id) ON DELETE CASCADE,

  -- Event info
  event_type VARCHAR(100) NOT NULL,
  payload JSONB NOT NULL,

  -- Delivery
  status VARCHAR(20) DEFAULT 'pending', -- pending, succeeded, failed
  attempts INTEGER DEFAULT 0,
  max_attempts INTEGER DEFAULT 3,

  -- Response
  response_status_code INTEGER,
  response_body TEXT,

  -- Timing
  next_retry_at TIMESTAMP,
  delivered_at TIMESTAMP,

  -- Timestamps
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_webhook_deliveries_webhook_id ON webhook_deliveries(webhook_id);
CREATE INDEX idx_webhook_deliveries_status ON webhook_deliveries(status);
CREATE INDEX idx_webhook_deliveries_next_retry_at ON webhook_deliveries(next_retry_at);

-- ================================================================
-- AUDIT LOGS
-- ================================================================

CREATE TABLE audit_logs (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  organization_id UUID REFERENCES organizations(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE SET NULL,

  -- Action
  action VARCHAR(100) NOT NULL,
  entity_type VARCHAR(100),
  entity_id UUID,

  -- Changes
  changes JSONB,

  -- Context
  ip_address VARCHAR(45),
  user_agent TEXT,

  -- Timestamp
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_audit_logs_organization_id ON audit_logs(organization_id);
CREATE INDEX idx_audit_logs_user_id ON audit_logs(user_id);
CREATE INDEX idx_audit_logs_entity_type ON audit_logs(entity_type);
CREATE INDEX idx_audit_logs_created_at ON audit_logs(created_at);

-- ================================================================
-- TRIGGERS FOR updated_at
-- ================================================================

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply trigger to all tables with updated_at column
CREATE TRIGGER update_organizations_updated_at BEFORE UPDATE ON organizations FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_plans_updated_at BEFORE UPDATE ON plans FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_subscriptions_updated_at BEFORE UPDATE ON subscriptions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_invoices_updated_at BEFORE UPDATE ON invoices FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_payments_updated_at BEFORE UPDATE ON payments FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_coupons_updated_at BEFORE UPDATE ON coupons FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_webhooks_updated_at BEFORE UPDATE ON webhooks FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ================================================================
-- SEED DATA (Demo organization)
-- ================================================================

-- Insert demo organization
INSERT INTO organizations (id, name, slug, email, country, default_currency)
VALUES ('00000000-0000-0000-0000-000000000001', 'Demo Organization', 'demo-org', 'demo@zora-platform.com', 'FR', 'EUR');

-- Insert demo admin user
INSERT INTO users (organization_id, email, password_hash, first_name, last_name, role, is_active, is_email_verified)
VALUES ('00000000-0000-0000-0000-000000000001', 'admin@demo.com', '$2b$10$dummyhash', 'Admin', 'User', 'admin', true, true);

-- ================================================================
-- COMMENTS
-- ================================================================

COMMENT ON TABLE organizations IS 'Multi-tenant organizations';
COMMENT ON TABLE users IS 'Platform users with authentication';
COMMENT ON TABLE customers IS 'End customers (B2C or B2B)';
COMMENT ON TABLE products IS 'Products offered by the organization';
COMMENT ON TABLE plans IS 'Subscription plans with pricing';
COMMENT ON TABLE subscriptions IS 'Active subscriptions';
COMMENT ON TABLE invoices IS 'Generated invoices';
COMMENT ON TABLE payments IS 'Payment transactions';
COMMENT ON TABLE usage_records IS 'Usage data for metered billing';
COMMENT ON TABLE webhooks IS 'Webhook endpoints';
COMMENT ON TABLE audit_logs IS 'Audit trail for all actions';
