import {
  Injectable,
  NotFoundException,
  ConflictException,
  Logger,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository, ILike } from 'typeorm';
import { Customer, CustomerType } from './entities/customer.entity';
import { CreateCustomerDto } from './dto/create-customer.dto';
import { UpdateCustomerDto } from './dto/update-customer.dto';

@Injectable()
export class CustomersService {
  private readonly logger = new Logger(CustomersService.name);

  constructor(
    @InjectRepository(Customer)
    private customerRepository: Repository<Customer>,
  ) {}

  /**
   * Create a new customer
   */
  async create(
    organizationId: string,
    createDto: CreateCustomerDto,
  ): Promise<Customer> {
    this.logger.log(`Creating customer with email ${createDto.email}`);

    // Check if customer with this email already exists
    const existing = await this.customerRepository.findOne({
      where: {
        organizationId,
        email: createDto.email,
      },
    });

    if (existing) {
      throw new ConflictException(
        `Customer with email ${createDto.email} already exists`,
      );
    }

    // Validate required fields based on customer type
    if (createDto.customerType === CustomerType.INDIVIDUAL) {
      if (!createDto.firstName || !createDto.lastName) {
        throw new ConflictException(
          'First name and last name are required for individual customers',
        );
      }
    } else if (createDto.customerType === CustomerType.COMPANY) {
      if (!createDto.companyName) {
        throw new ConflictException(
          'Company name is required for company customers',
        );
      }
    }

    const customer = this.customerRepository.create({
      organizationId,
      ...createDto,
    });

    const saved = await this.customerRepository.save(customer);
    this.logger.log(`Customer created with ID: ${saved.id}`);

    return saved;
  }

  /**
   * Find all customers with pagination and filters
   */
  async findAll(
    organizationId: string,
    page = 1,
    limit = 20,
    filters?: {
      search?: string;
      customerType?: CustomerType;
      segment?: string;
      tags?: string[];
      isActive?: boolean;
    },
  ): Promise<{ data: Customer[]; total: number }> {
    const query = this.customerRepository
      .createQueryBuilder('customer')
      .where('customer.organization_id = :organizationId', { organizationId })
      .andWhere('customer.deleted_at IS NULL');

    // Search by name or email
    if (filters?.search) {
      query.andWhere(
        '(customer.first_name ILIKE :search OR customer.last_name ILIKE :search OR customer.company_name ILIKE :search OR customer.email ILIKE :search)',
        { search: `%${filters.search}%` },
      );
    }

    // Filter by customer type
    if (filters?.customerType) {
      query.andWhere('customer.customer_type = :customerType', {
        customerType: filters.customerType,
      });
    }

    // Filter by segment
    if (filters?.segment) {
      query.andWhere('customer.segment = :segment', {
        segment: filters.segment,
      });
    }

    // Filter by tags
    if (filters?.tags && filters.tags.length > 0) {
      query.andWhere('customer.tags && :tags', { tags: filters.tags });
    }

    // Filter by active status
    if (filters?.isActive !== undefined) {
      query.andWhere('customer.is_active = :isActive', {
        isActive: filters.isActive,
      });
    }

    const [data, total] = await query
      .orderBy('customer.created_at', 'DESC')
      .skip((page - 1) * limit)
      .take(limit)
      .getManyAndCount();

    return { data, total };
  }

  /**
   * Find one customer by ID
   */
  async findOne(id: string): Promise<Customer> {
    const customer = await this.customerRepository.findOne({
      where: { id },
    });

    if (!customer) {
      throw new NotFoundException(`Customer with ID ${id} not found`);
    }

    return customer;
  }

  /**
   * Find customer by email
   */
  async findByEmail(
    organizationId: string,
    email: string,
  ): Promise<Customer | null> {
    return this.customerRepository.findOne({
      where: { organizationId, email },
    });
  }

  /**
   * Update a customer
   */
  async update(id: string, updateDto: UpdateCustomerDto): Promise<Customer> {
    const customer = await this.findOne(id);

    // If email is being updated, check for conflicts
    if (updateDto.email && updateDto.email !== customer.email) {
      const existing = await this.customerRepository.findOne({
        where: {
          organizationId: customer.organizationId,
          email: updateDto.email,
        },
      });

      if (existing) {
        throw new ConflictException(
          `Customer with email ${updateDto.email} already exists`,
        );
      }
    }

    Object.assign(customer, updateDto);

    const updated = await this.customerRepository.save(customer);
    this.logger.log(`Customer ${id} updated`);

    return updated;
  }

  /**
   * Delete a customer (soft delete)
   */
  async remove(id: string): Promise<void> {
    const customer = await this.findOne(id);
    await this.customerRepository.softDelete(id);
    this.logger.log(`Customer ${id} soft deleted`);
  }

  /**
   * Activate a customer
   */
  async activate(id: string): Promise<Customer> {
    const customer = await this.findOne(id);
    customer.isActive = true;
    return this.customerRepository.save(customer);
  }

  /**
   * Deactivate a customer
   */
  async deactivate(id: string): Promise<Customer> {
    const customer = await this.findOne(id);
    customer.isActive = false;
    return this.customerRepository.save(customer);
  }

  /**
   * Add tags to a customer
   */
  async addTags(id: string, tags: string[]): Promise<Customer> {
    const customer = await this.findOne(id);
    const existingTags = customer.tags || [];
    customer.tags = [...new Set([...existingTags, ...tags])];
    return this.customerRepository.save(customer);
  }

  /**
   * Remove tags from a customer
   */
  async removeTags(id: string, tags: string[]): Promise<Customer> {
    const customer = await this.findOne(id);
    customer.tags = (customer.tags || []).filter((tag) => !tags.includes(tag));
    return this.customerRepository.save(customer);
  }

  /**
   * Get customer statistics
   */
  async getStats(organizationId: string): Promise<{
    total: number;
    active: number;
    inactive: number;
    individuals: number;
    companies: number;
  }> {
    const customers = await this.customerRepository.find({
      where: { organizationId },
    });

    return {
      total: customers.length,
      active: customers.filter((c) => c.isActive).length,
      inactive: customers.filter((c) => !c.isActive).length,
      individuals: customers.filter(
        (c) => c.customerType === CustomerType.INDIVIDUAL,
      ).length,
      companies: customers.filter(
        (c) => c.customerType === CustomerType.COMPANY,
      ).length,
    };
  }

  /**
   * Get all unique segments
   */
  async getSegments(organizationId: string): Promise<string[]> {
    const result = await this.customerRepository
      .createQueryBuilder('customer')
      .select('DISTINCT customer.segment', 'segment')
      .where('customer.organization_id = :organizationId', { organizationId })
      .andWhere('customer.segment IS NOT NULL')
      .getRawMany();

    return result.map((r) => r.segment).filter(Boolean);
  }

  /**
   * Get all unique tags
   */
  async getTags(organizationId: string): Promise<string[]> {
    const customers = await this.customerRepository.find({
      where: { organizationId },
      select: ['tags'],
    });

    const allTags = customers.flatMap((c) => c.tags || []);
    return [...new Set(allTags)];
  }

  /**
   * Bulk import customers
   */
  async bulkImport(
    organizationId: string,
    customers: CreateCustomerDto[],
  ): Promise<{ success: number; failed: number; errors: any[] }> {
    const results = {
      success: 0,
      failed: 0,
      errors: [] as any[],
    };

    for (const customerDto of customers) {
      try {
        await this.create(organizationId, customerDto);
        results.success++;
      } catch (error) {
        results.failed++;
        results.errors.push({
          email: customerDto.email,
          error: error.message,
        });
      }
    }

    this.logger.log(
      `Bulk import completed: ${results.success} success, ${results.failed} failed`,
    );

    return results;
  }
}
