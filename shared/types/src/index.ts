// ================================================================
// ZORA Platform - Shared TypeScript Types
// ================================================================

// ================================================================
// ENUMS
// ================================================================

export enum SubscriptionStatus {
  DRAFT = 'draft',
  ACTIVE = 'active',
  SUSPENDED = 'suspended',
  CANCELLED = 'cancelled',
  EXPIRED = 'expired',
  PENDING = 'pending',
}

export enum BillingCycle {
  MONTHLY = 'monthly',
  QUARTERLY = 'quarterly',
  SEMIANNUAL = 'semiannual',
  ANNUAL = 'annual',
  BIENNIAL = 'biennial',
  CUSTOM = 'custom',
}

export enum InvoiceStatus {
  DRAFT = 'draft',
  OPEN = 'open',
  PAID = 'paid',
  VOID = 'void',
  UNCOLLECTIBLE = 'uncollectible',
  PARTIAL = 'partial',
}

export enum PaymentStatus {
  PENDING = 'pending',
  PROCESSING = 'processing',
  SUCCEEDED = 'succeeded',
  FAILED = 'failed',
  REFUNDED = 'refunded',
  CANCELLED = 'cancelled',
}

export enum PaymentMethodType {
  CARD = 'card',
  SEPA_DEBIT = 'sepa_debit',
  BANK_TRANSFER = 'bank_transfer',
  PAYPAL = 'paypal',
  FLOUCI = 'flouci',
  D17 = 'd17',
  CLICTOPAY = 'clictopay',
  WALLET = 'wallet',
}

export enum PricingModel {
  FLAT_RATE = 'flat_rate',
  PER_UNIT = 'per_unit',
  TIERED = 'tiered',
  VOLUME = 'volume',
  STAIRSTEP = 'stairstep',
  USAGE_BASED = 'usage_based',
  HYBRID = 'hybrid',
}

export enum Currency {
  EUR = 'EUR',
  TND = 'TND',
  USD = 'USD',
  GBP = 'GBP',
  CHF = 'CHF',
}

export enum TaxType {
  VAT = 'vat',
  SALES_TAX = 'sales_tax',
  GST = 'gst',
  OTHER = 'other',
}

export enum CustomerType {
  INDIVIDUAL = 'individual',
  COMPANY = 'company',
}

export enum UserRole {
  ADMIN = 'admin',
  USER = 'user',
  VIEWER = 'viewer',
}

// ================================================================
// BASE TYPES
// ================================================================

export interface BaseEntity {
  id: string;
  createdAt: Date;
  updatedAt: Date;
  deletedAt?: Date | null;
}

export interface Address {
  line1: string;
  line2?: string;
  city: string;
  state?: string;
  postalCode: string;
  country: string; // ISO 3166-1 alpha-2
}

export interface Money {
  amount: number;
  currency: Currency;
}

// ================================================================
// ORGANIZATION
// ================================================================

export interface Organization extends BaseEntity {
  name: string;
  slug: string;
  email: string;
  phone?: string;
  website?: string;
  address?: Address;
  vatNumber?: string;
  taxId?: string;
  defaultCurrency: Currency;
  defaultLanguage: string;
  timezone: string;
  metadata?: Record<string, any>;
  isActive: boolean;
}

// ================================================================
// USER
// ================================================================

export interface User extends BaseEntity {
  organizationId: string;
  email: string;
  firstName?: string;
  lastName?: string;
  phone?: string;
  avatarUrl?: string;
  language?: string;
  timezone?: string;
  role: UserRole;
  permissions: string[];
  isActive: boolean;
  isEmailVerified: boolean;
  emailVerifiedAt?: Date;
  twoFactorEnabled: boolean;
  lastLoginAt?: Date;
  lastLoginIp?: string;
}

// ================================================================
// CUSTOMER
// ================================================================

export interface Customer extends BaseEntity {
  organizationId: string;
  customerType: CustomerType;
  email: string;
  phone?: string;
  firstName?: string;
  lastName?: string;
  companyName?: string;
  vatNumber?: string;
  taxId?: string;
  billingAddress?: Address;
  shippingAddress?: Address;
  language: string;
  currency: Currency;
  tags?: string[];
  segment?: string;
  metadata?: Record<string, any>;
  isActive: boolean;
}

// ================================================================
// PRODUCT & PLAN
// ================================================================

export interface Product extends BaseEntity {
  organizationId: string;
  name: string;
  description?: string;
  sku?: string;
  productType: string;
  category?: string;
  tags?: string[];
  isActive: boolean;
  metadata?: Record<string, any>;
}

export interface PlanFeature {
  name: string;
  value: string | number | boolean;
  enabled: boolean;
}

export interface Plan extends BaseEntity {
  organizationId: string;
  productId?: string;
  name: string;
  description?: string;
  billingCycle: BillingCycle;
  trialPeriodDays: number;
  pricingModel: PricingModel;
  currency: Currency;
  features: PlanFeature[];
  limits?: Record<string, number>;
  isActive: boolean;
  isPublic: boolean;
  metadata?: Record<string, any>;
}

export interface PricingTier {
  id: string;
  planId: string;
  tierOrder: number;
  minQuantity?: number;
  maxQuantity?: number;
  unitPrice: number;
  flatFee: number;
}

// ================================================================
// SUBSCRIPTION
// ================================================================

export interface Subscription extends BaseEntity {
  organizationId: string;
  customerId: string;
  planId?: string;
  status: SubscriptionStatus;
  trialStartDate?: Date;
  trialEndDate?: Date;
  startDate: Date;
  endDate?: Date;
  currentPeriodStart?: Date;
  currentPeriodEnd?: Date;
  billingCycle: BillingCycle;
  billingDay?: number;
  currency: Currency;
  quantity: number;
  autoRenew: boolean;
  cancelAtPeriodEnd: boolean;
  cancelledAt?: Date;
  cancellationReason?: string;
  metadata?: Record<string, any>;
}

export interface SubscriptionItem extends BaseEntity {
  subscriptionId: string;
  planId?: string;
  description?: string;
  quantity: number;
  unitPrice: number;
}

// ================================================================
// INVOICE
// ================================================================

export interface Invoice extends BaseEntity {
  organizationId: string;
  customerId: string;
  subscriptionId?: string;
  invoiceNumber: string;
  status: InvoiceStatus;
  currency: Currency;
  subtotal: number;
  taxAmount: number;
  discountAmount: number;
  total: number;
  amountPaid: number;
  amountDue: number;
  invoiceDate: Date;
  dueDate?: Date;
  paidAt?: Date;
  periodStart?: Date;
  periodEnd?: Date;
  paymentTerms?: string;
  notes?: string;
  pdfUrl?: string;
  metadata?: Record<string, any>;
}

export interface InvoiceItem extends BaseEntity {
  invoiceId: string;
  subscriptionItemId?: string;
  description: string;
  quantity: number;
  unitPrice: number;
  amount: number;
  taxRate: number;
  taxAmount: number;
  periodStart?: Date;
  periodEnd?: Date;
  metadata?: Record<string, any>;
}

// ================================================================
// PAYMENT
// ================================================================

export interface PaymentMethod extends BaseEntity {
  organizationId: string;
  customerId: string;
  type: PaymentMethodType;
  cardBrand?: string;
  cardLast4?: string;
  cardExpMonth?: number;
  cardExpYear?: number;
  bankName?: string;
  accountLast4?: string;
  provider?: string;
  providerPaymentMethodId?: string;
  isDefault: boolean;
  isActive: boolean;
  metadata?: Record<string, any>;
}

export interface Payment extends BaseEntity {
  organizationId: string;
  customerId: string;
  invoiceId?: string;
  paymentMethodId?: string;
  status: PaymentStatus;
  currency: Currency;
  amount: number;
  fee: number;
  netAmount?: number;
  provider?: string;
  providerTransactionId?: string;
  failureCode?: string;
  failureMessage?: string;
  refunded: boolean;
  refundedAmount: number;
  refundedAt?: Date;
  metadata?: Record<string, any>;
}

// ================================================================
// USAGE
// ================================================================

export interface UsageRecord {
  id: string;
  organizationId: string;
  subscriptionId: string;
  metricName: string;
  quantity: number;
  timestamp: Date;
  metadata?: Record<string, any>;
  createdAt: Date;
}

// ================================================================
// COUPON
// ================================================================

export interface Coupon extends BaseEntity {
  organizationId: string;
  code: string;
  name?: string;
  discountType: 'percentage' | 'fixed_amount';
  discountValue: number;
  currency?: Currency;
  duration: 'once' | 'repeating' | 'forever';
  durationInMonths?: number;
  maxRedemptions?: number;
  redemptionsCount: number;
  validFrom?: Date;
  validUntil?: Date;
  isActive: boolean;
  metadata?: Record<string, any>;
}

// ================================================================
// WEBHOOK
// ================================================================

export interface Webhook extends BaseEntity {
  organizationId: string;
  url: string;
  description?: string;
  events: string[];
  isActive: boolean;
  signingSecret?: string;
  metadata?: Record<string, any>;
}

export interface WebhookDelivery extends BaseEntity {
  webhookId: string;
  eventType: string;
  payload: Record<string, any>;
  status: 'pending' | 'succeeded' | 'failed';
  attempts: number;
  maxAttempts: number;
  responseStatusCode?: number;
  responseBody?: string;
  nextRetryAt?: Date;
  deliveredAt?: Date;
}

// ================================================================
// AUDIT LOG
// ================================================================

export interface AuditLog {
  id: string;
  organizationId?: string;
  userId?: string;
  action: string;
  entityType?: string;
  entityId?: string;
  changes?: Record<string, any>;
  ipAddress?: string;
  userAgent?: string;
  createdAt: Date;
}

// ================================================================
// API RESPONSES
// ================================================================

export interface ApiResponse<T = any> {
  success: boolean;
  data?: T;
  error?: ApiError;
  metadata?: ApiMetadata;
}

export interface ApiError {
  code: string;
  message: string;
  details?: Record<string, any>;
}

export interface ApiMetadata {
  page?: number;
  limit?: number;
  total?: number;
  hasMore?: boolean;
}

export interface PaginatedResponse<T> {
  data: T[];
  metadata: {
    page: number;
    limit: number;
    total: number;
    totalPages: number;
    hasMore: boolean;
  };
}

// ================================================================
// ANALYTICS
// ================================================================

export interface MetricData {
  date: string;
  value: number;
}

export interface MRRData {
  current: number;
  previous: number;
  change: number;
  changePercentage: number;
  breakdown: {
    new: number;
    expansion: number;
    contraction: number;
    churn: number;
  };
}

export interface ChurnData {
  customerChurnRate: number;
  revenueChurnRate: number;
  churnedCustomers: number;
  churnedRevenue: number;
}

export interface DashboardMetrics {
  mrr: MRRData;
  arr: number;
  activeSubscriptions: number;
  totalCustomers: number;
  churn: ChurnData;
  ltv: number;
  cac: number;
}
