import {
  Injectable,
  NotFoundException,
  BadRequestException,
  Logger,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import {
  Subscription,
  SubscriptionStatus,
  BillingCycle,
} from './entities/subscription.entity';
import { CreateSubscriptionDto } from './dto/create-subscription.dto';
import { UpdateSubscriptionDto } from './dto/update-subscription.dto';
import { CancelSubscriptionDto } from './dto/cancel-subscription.dto';

@Injectable()
export class SubscriptionsService {
  private readonly logger = new Logger(SubscriptionsService.name);

  constructor(
    @InjectRepository(Subscription)
    private subscriptionRepository: Repository<Subscription>,
  ) {}

  /**
   * Create a new subscription
   */
  async create(
    organizationId: string,
    createDto: CreateSubscriptionDto,
  ): Promise<Subscription> {
    this.logger.log(
      `Creating subscription for customer ${createDto.customerId}`,
    );

    const startDate = createDto.startDate
      ? new Date(createDto.startDate)
      : new Date();

    const subscription = this.subscriptionRepository.create({
      organizationId,
      customerId: createDto.customerId,
      planId: createDto.planId,
      startDate,
      billingCycle: createDto.billingCycle || BillingCycle.MONTHLY,
      currency: createDto.currency,
      quantity: createDto.quantity || 1,
      autoRenew: createDto.autoRenew ?? true,
      status: SubscriptionStatus.PENDING,
      metadata: createDto.metadata || {},
    });

    // Set trial period if specified
    if (createDto.trialPeriodDays && createDto.trialPeriodDays > 0) {
      subscription.trialStartDate = startDate;
      subscription.trialEndDate = new Date(
        startDate.getTime() + createDto.trialPeriodDays * 24 * 60 * 60 * 1000,
      );
    }

    // Calculate current period
    subscription.currentPeriodStart = subscription.trialEndDate || startDate;
    subscription.currentPeriodEnd = this.calculatePeriodEnd(
      subscription.currentPeriodStart,
      subscription.billingCycle,
    );

    const saved = await this.subscriptionRepository.save(subscription);

    this.logger.log(`Subscription created with ID: ${saved.id}`);
    return saved;
  }

  /**
   * Activate a pending subscription
   */
  async activate(id: string): Promise<Subscription> {
    const subscription = await this.findOne(id);

    if (subscription.status !== SubscriptionStatus.PENDING) {
      throw new BadRequestException(
        'Only pending subscriptions can be activated',
      );
    }

    subscription.status = SubscriptionStatus.ACTIVE;
    return this.subscriptionRepository.save(subscription);
  }

  /**
   * Find all subscriptions with pagination
   */
  async findAll(
    organizationId: string,
    page = 1,
    limit = 20,
    filters?: {
      customerId?: string;
      status?: SubscriptionStatus;
      planId?: string;
    },
  ): Promise<{ data: Subscription[]; total: number }> {
    const query = this.subscriptionRepository
      .createQueryBuilder('subscription')
      .where('subscription.organization_id = :organizationId', {
        organizationId,
      })
      .andWhere('subscription.deleted_at IS NULL');

    if (filters?.customerId) {
      query.andWhere('subscription.customer_id = :customerId', {
        customerId: filters.customerId,
      });
    }

    if (filters?.status) {
      query.andWhere('subscription.status = :status', {
        status: filters.status,
      });
    }

    if (filters?.planId) {
      query.andWhere('subscription.plan_id = :planId', {
        planId: filters.planId,
      });
    }

    const [data, total] = await query
      .orderBy('subscription.created_at', 'DESC')
      .skip((page - 1) * limit)
      .take(limit)
      .getManyAndCount();

    return { data, total };
  }

  /**
   * Find one subscription by ID
   */
  async findOne(id: string): Promise<Subscription> {
    const subscription = await this.subscriptionRepository.findOne({
      where: { id },
    });

    if (!subscription) {
      throw new NotFoundException(`Subscription with ID ${id} not found`);
    }

    return subscription;
  }

  /**
   * Update a subscription
   */
  async update(
    id: string,
    updateDto: UpdateSubscriptionDto,
  ): Promise<Subscription> {
    const subscription = await this.findOne(id);

    // Handle plan change (upgrade/downgrade)
    if (updateDto.planId && updateDto.planId !== subscription.planId) {
      await this.changePlan(subscription, updateDto.planId);
    }

    // Update other fields
    Object.assign(subscription, updateDto);

    return this.subscriptionRepository.save(subscription);
  }

  /**
   * Cancel a subscription
   */
  async cancel(
    id: string,
    cancelDto: CancelSubscriptionDto,
  ): Promise<Subscription> {
    const subscription = await this.findOne(id);

    if (!subscription.canCancel()) {
      throw new BadRequestException(
        'Subscription cannot be cancelled in its current state',
      );
    }

    subscription.cancelledAt = new Date();
    subscription.cancellationReason = cancelDto.cancellationReason;

    if (cancelDto.cancelImmediately) {
      subscription.status = SubscriptionStatus.CANCELLED;
      subscription.endDate = new Date();
    } else {
      subscription.cancelAtPeriodEnd = true;
      subscription.endDate = subscription.currentPeriodEnd;
    }

    this.logger.log(`Subscription ${id} cancelled`);
    return this.subscriptionRepository.save(subscription);
  }

  /**
   * Pause (suspend) a subscription
   */
  async pause(id: string): Promise<Subscription> {
    const subscription = await this.findOne(id);

    if (subscription.status !== SubscriptionStatus.ACTIVE) {
      throw new BadRequestException('Only active subscriptions can be paused');
    }

    subscription.status = SubscriptionStatus.SUSPENDED;
    return this.subscriptionRepository.save(subscription);
  }

  /**
   * Resume a suspended subscription
   */
  async resume(id: string): Promise<Subscription> {
    const subscription = await this.findOne(id);

    if (subscription.status !== SubscriptionStatus.SUSPENDED) {
      throw new BadRequestException(
        'Only suspended subscriptions can be resumed',
      );
    }

    subscription.status = SubscriptionStatus.ACTIVE;
    return this.subscriptionRepository.save(subscription);
  }

  /**
   * Delete a subscription (soft delete)
   */
  async remove(id: string): Promise<void> {
    const subscription = await this.findOne(id);
    await this.subscriptionRepository.softDelete(id);
    this.logger.log(`Subscription ${id} soft deleted`);
  }

  /**
   * Get subscription statistics for an organization
   */
  async getStats(organizationId: string): Promise<{
    total: number;
    active: number;
    trialing: number;
    cancelled: number;
    suspended: number;
  }> {
    const subscriptions = await this.subscriptionRepository.find({
      where: { organizationId },
    });

    return {
      total: subscriptions.length,
      active: subscriptions.filter((s) => s.status === SubscriptionStatus.ACTIVE)
        .length,
      trialing: subscriptions.filter((s) => s.isInTrial()).length,
      cancelled: subscriptions.filter(
        (s) => s.status === SubscriptionStatus.CANCELLED,
      ).length,
      suspended: subscriptions.filter(
        (s) => s.status === SubscriptionStatus.SUSPENDED,
      ).length,
    };
  }

  /**
   * Check for subscriptions that need to be renewed
   */
  async findDueForRenewal(): Promise<Subscription[]> {
    const today = new Date();
    today.setHours(0, 0, 0, 0);

    return this.subscriptionRepository
      .createQueryBuilder('subscription')
      .where('subscription.status = :status', {
        status: SubscriptionStatus.ACTIVE,
      })
      .andWhere('subscription.auto_renew = true')
      .andWhere('subscription.current_period_end <= :today', { today })
      .getMany();
  }

  /**
   * Check for trials ending soon
   */
  async findTrialsEndingSoon(days: number = 3): Promise<Subscription[]> {
    const futureDate = new Date();
    futureDate.setDate(futureDate.getDate() + days);

    return this.subscriptionRepository
      .createQueryBuilder('subscription')
      .where('subscription.status = :status', {
        status: SubscriptionStatus.ACTIVE,
      })
      .andWhere('subscription.trial_end_date IS NOT NULL')
      .andWhere('subscription.trial_end_date <= :futureDate', { futureDate })
      .andWhere('subscription.trial_end_date > NOW()')
      .getMany();
  }

  // ===========================
  // Private helper methods
  // ===========================

  /**
   * Change subscription plan (upgrade/downgrade)
   */
  private async changePlan(
    subscription: Subscription,
    newPlanId: string,
  ): Promise<void> {
    if (!subscription.canUpgrade()) {
      throw new BadRequestException(
        'Subscription cannot be changed in its current state',
      );
    }

    const oldPlanId = subscription.planId;
    subscription.planId = newPlanId;

    this.logger.log(
      `Subscription ${subscription.id} changed from plan ${oldPlanId} to ${newPlanId}`,
    );

    // TODO: Calculate proration and create invoice adjustment
    // This will be implemented in the billing service
  }

  /**
   * Calculate period end date based on billing cycle
   */
  private calculatePeriodEnd(startDate: Date, cycle: BillingCycle): Date {
    const endDate = new Date(startDate);

    switch (cycle) {
      case BillingCycle.MONTHLY:
        endDate.setMonth(endDate.getMonth() + 1);
        break;
      case BillingCycle.QUARTERLY:
        endDate.setMonth(endDate.getMonth() + 3);
        break;
      case BillingCycle.SEMIANNUAL:
        endDate.setMonth(endDate.getMonth() + 6);
        break;
      case BillingCycle.ANNUAL:
        endDate.setFullYear(endDate.getFullYear() + 1);
        break;
      case BillingCycle.BIENNIAL:
        endDate.setFullYear(endDate.getFullYear() + 2);
        break;
      default:
        endDate.setMonth(endDate.getMonth() + 1);
    }

    return endDate;
  }

  /**
   * Renew a subscription (move to next billing period)
   */
  async renew(id: string): Promise<Subscription> {
    const subscription = await this.findOne(id);

    if (!subscription.shouldRenew()) {
      throw new BadRequestException('Subscription is not set to auto-renew');
    }

    // Move to next period
    subscription.currentPeriodStart = subscription.currentPeriodEnd;
    subscription.currentPeriodEnd = this.calculatePeriodEnd(
      subscription.currentPeriodStart,
      subscription.billingCycle,
    );

    this.logger.log(`Subscription ${id} renewed for next period`);
    return this.subscriptionRepository.save(subscription);
  }
}
