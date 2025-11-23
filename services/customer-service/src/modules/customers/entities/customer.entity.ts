import {
  Entity,
  PrimaryGeneratedColumn,
  Column,
  CreateDateColumn,
  UpdateDateColumn,
  DeleteDateColumn,
  Index,
} from 'typeorm';

export enum CustomerType {
  INDIVIDUAL = 'individual',
  COMPANY = 'company',
}

export enum Currency {
  EUR = 'EUR',
  TND = 'TND',
  USD = 'USD',
  GBP = 'GBP',
  CHF = 'CHF',
}

export interface Address {
  line1: string;
  line2?: string;
  city: string;
  state?: string;
  postalCode: string;
  country: string; // ISO 3166-1 alpha-2
}

@Entity('customers')
export class Customer {
  @PrimaryGeneratedColumn('uuid')
  id: string;

  @Column({ type: 'uuid', name: 'organization_id' })
  @Index()
  organizationId: string;

  @Column({
    type: 'varchar',
    name: 'customer_type',
    length: 20,
    default: CustomerType.INDIVIDUAL,
  })
  customerType: CustomerType;

  @Column({ type: 'varchar', length: 255 })
  @Index()
  email: string;

  @Column({ type: 'varchar', length: 50, nullable: true })
  phone: string;

  // Individual customer fields
  @Column({ type: 'varchar', name: 'first_name', length: 100, nullable: true })
  firstName: string;

  @Column({ type: 'varchar', name: 'last_name', length: 100, nullable: true })
  lastName: string;

  // Company customer fields
  @Column({ type: 'varchar', name: 'company_name', length: 255, nullable: true })
  companyName: string;

  @Column({ type: 'varchar', name: 'vat_number', length: 50, nullable: true })
  vatNumber: string;

  @Column({ type: 'varchar', name: 'tax_id', length: 50, nullable: true })
  taxId: string;

  // Addresses
  @Column({ type: 'jsonb', name: 'billing_address', nullable: true })
  billingAddress: Address;

  @Column({ type: 'jsonb', name: 'shipping_address', nullable: true })
  shippingAddress: Address;

  // Preferences
  @Column({ type: 'varchar', length: 5, default: 'en' })
  language: string;

  @Column({ type: 'enum', enum: Currency, default: Currency.EUR })
  currency: Currency;

  // Segmentation
  @Column({ type: 'text', array: true, nullable: true })
  tags: string[];

  @Column({ type: 'varchar', length: 100, nullable: true })
  segment: string;

  // Metadata
  @Column({ type: 'jsonb', default: {} })
  metadata: Record<string, any>;

  // Status
  @Column({ type: 'boolean', name: 'is_active', default: true })
  @Index()
  isActive: boolean;

  // Timestamps
  @CreateDateColumn({ name: 'created_at' })
  createdAt: Date;

  @UpdateDateColumn({ name: 'updated_at' })
  updatedAt: Date;

  @DeleteDateColumn({ name: 'deleted_at' })
  deletedAt: Date;

  // Helper methods
  getFullName(): string {
    if (this.customerType === CustomerType.COMPANY) {
      return this.companyName;
    }
    return `${this.firstName} ${this.lastName}`.trim();
  }

  isCompany(): boolean {
    return this.customerType === CustomerType.COMPANY;
  }

  hasTag(tag: string): boolean {
    return this.tags?.includes(tag) || false;
  }
}
