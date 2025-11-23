import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  DeleteDateColumn,
  ManyToOne,
  JoinColumn,
  OneToMany,
} from 'typeorm';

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

export enum Currency {
  EUR = 'EUR',
  TND = 'TND',
  USD = 'USD',
  GBP = 'GBP',
  CHF = 'CHF',
}

@Entity('subscriptions')
export class Subscription {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid', name: 'organization_id' })
  organizationId: string;

  @Column({ type: 'uuid', name: 'customer_id' })
  customerId: string;

  @Column({ type: 'uuid', name: 'plan_id', nullable: true })
  planId: string;

  @Column({
    type: 'enum',
    enum: SubscriptionStatus,
    default: SubscriptionStatus.DRAFT,
  })
  status: SubscriptionStatus;

  @Column({ type: 'date', name: 'trial_start_date', nullable: true })
  trialStartDate: Date;

  @Column({ type: 'date', name: 'trial_end_date', nullable: true })
  trialEndDate: Date;

  @Column({ type: 'date', name: 'start_date' })
  startDate: Date;

  @Column({ type: 'date', name: 'end_date', nullable: true })
  endDate: Date;

  @Column({ type: 'date', name: 'current_period_start', nullable: true })
  currentPeriodStart: Date;

  @Column({ type: 'date', name: 'current_period_end', nullable: true })
  currentPeriodEnd: Date;

  @Column({
    type: 'enum',
    enum: BillingCycle,
    name: 'billing_cycle',
    default: BillingCycle.MONTHLY,
  })
  billingCycle: BillingCycle;

  @Column({ type: 'int', name: 'billing_day', nullable: true })
  billingDay: number;

  @Column({
    type: 'enum',
    enum: Currency,
    default: Currency.EUR,
  })
  currency: Currency;

  @Column({ type: 'int', default: 1 })
  quantity: number;

  @Column({ type: 'boolean', name: 'auto_renew', default: true })
  autoRenew: boolean;

  @Column({ type: 'boolean', name: 'cancel_at_period_end', default: false })
  cancelAtPeriodEnd: boolean;

  @Column({ type: 'timestamp', name: 'cancelled_at', nullable: true })
  cancelledAt: Date;

  @Column({ type: 'text', name: 'cancellation_reason', nullable: true })
  cancellationReason: string;

  @Column({ type: 'jsonb', default: {} })
  metadata: Record<string, any>;

  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  @DeleteDateColumn({ name: 'deleted_at' })
  deletedAt: Date;

  // Helper methods
  isActive(): boolean {
    return this.status === SubscriptionStatus.ACTIVE;
  }

  isInTrial(): boolean {
    if (!this.trialEndDate) return false;
    return new Date() < this.trialEndDate;
  }

  shouldRenew(): boolean {
    return this.autoRenew && !this.cancelAtPeriodEnd;
  }

  canUpgrade(): boolean {
    return [SubscriptionStatus.ACTIVE, SubscriptionStatus.PENDING].includes(
      this.status,
    );
  }

  canCancel(): boolean {
    return [
      SubscriptionStatus.ACTIVE,
      SubscriptionStatus.PENDING,
      SubscriptionStatus.SUSPENDED,
    ].includes(this.status);
  }
}
