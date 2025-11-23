import {
  Controller,
  Get,
  Post,
  Body,
  Patch,
  Param,
  Delete,
  Query,
  HttpCode,
  HttpStatus,
  ParseUUIDPipe,
  UseGuards,
} from '@nestjs/common';
import {
  ApiTags,
  ApiOperation,
  ApiResponse,
  ApiBearerAuth,
  ApiQuery,
} from '@nestjs/swagger';
import { SubscriptionsService } from './subscriptions.service';
import { CreateSubscriptionDto } from './dto/create-subscription.dto';
import { UpdateSubscriptionDto } from './dto/update-subscription.dto';
import {
  CancelSubscriptionDto,
  PauseSubscriptionDto,
  ResumeSubscriptionDto,
} from './dto/cancel-subscription.dto';
import { SubscriptionStatus } from './entities/subscription.entity';

@ApiTags('subscriptions')
@Controller({ path: 'subscriptions', version: '1' })
// @UseGuards(JwtAuthGuard) // Uncomment when auth is implemented
@ApiBearerAuth()
export class SubscriptionsController {
  constructor(private readonly subscriptionsService: SubscriptionsService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new subscription' })
  @ApiResponse({
    status: 201,
    description: 'Subscription created successfully',
  })
  @ApiResponse({ status: 400, description: 'Bad request' })
  create(@Body() createDto: CreateSubscriptionDto) {
    // TODO: Get organizationId from JWT token
    const organizationId = '00000000-0000-0000-0000-000000000001';
    return this.subscriptionsService.create(organizationId, createDto);
  }

  @Get()
  @ApiOperation({ summary: 'Get all subscriptions' })
  @ApiQuery({ name: 'page', required: false, type: Number })
  @ApiQuery({ name: 'limit', required: false, type: Number })
  @ApiQuery({ name: 'customerId', required: false, type: String })
  @ApiQuery({ name: 'status', required: false, enum: SubscriptionStatus })
  @ApiQuery({ name: 'planId', required: false, type: String })
  @ApiResponse({ status: 200, description: 'List of subscriptions' })
  findAll(
    @Query('page') page?: number,
    @Query('limit') limit?: number,
    @Query('customerId') customerId?: string,
    @Query('status') status?: SubscriptionStatus,
    @Query('planId') planId?: string,
  ) {
    // TODO: Get organizationId from JWT token
    const organizationId = '00000000-0000-0000-0000-000000000001';
    return this.subscriptionsService.findAll(
      organizationId,
      page,
      limit,
      { customerId, status, planId },
    );
  }

  @Get('stats')
  @ApiOperation({ summary: 'Get subscription statistics' })
  @ApiResponse({ status: 200, description: 'Subscription statistics' })
  getStats() {
    // TODO: Get organizationId from JWT token
    const organizationId = '00000000-0000-0000-0000-000000000001';
    return this.subscriptionsService.getStats(organizationId);
  }

  @Get('due-for-renewal')
  @ApiOperation({ summary: 'Get subscriptions due for renewal' })
  @ApiResponse({ status: 200, description: 'Subscriptions due for renewal' })
  findDueForRenewal() {
    return this.subscriptionsService.findDueForRenewal();
  }

  @Get('trials-ending-soon')
  @ApiOperation({ summary: 'Get trials ending soon' })
  @ApiQuery({
    name: 'days',
    required: false,
    type: Number,
    description: 'Number of days to look ahead',
  })
  @ApiResponse({ status: 200, description: 'Trials ending soon' })
  findTrialsEndingSoon(@Query('days') days?: number) {
    return this.subscriptionsService.findTrialsEndingSoon(days);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get a subscription by ID' })
  @ApiResponse({ status: 200, description: 'Subscription found' })
  @ApiResponse({ status: 404, description: 'Subscription not found' })
  findOne(@Param('id', ParseUUIDPipe) id: string) {
    return this.subscriptionsService.findOne(id);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a subscription' })
  @ApiResponse({ status: 200, description: 'Subscription updated' })
  @ApiResponse({ status: 404, description: 'Subscription not found' })
  update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() updateDto: UpdateSubscriptionDto,
  ) {
    return this.subscriptionsService.update(id, updateDto);
  }

  @Post(':id/activate')
  @ApiOperation({ summary: 'Activate a pending subscription' })
  @ApiResponse({ status: 200, description: 'Subscription activated' })
  @ApiResponse({ status: 400, description: 'Cannot activate subscription' })
  activate(@Param('id', ParseUUIDPipe) id: string) {
    return this.subscriptionsService.activate(id);
  }

  @Post(':id/cancel')
  @ApiOperation({ summary: 'Cancel a subscription' })
  @ApiResponse({ status: 200, description: 'Subscription cancelled' })
  @ApiResponse({ status: 400, description: 'Cannot cancel subscription' })
  cancel(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() cancelDto: CancelSubscriptionDto,
  ) {
    return this.subscriptionsService.cancel(id, cancelDto);
  }

  @Post(':id/pause')
  @ApiOperation({ summary: 'Pause (suspend) a subscription' })
  @ApiResponse({ status: 200, description: 'Subscription paused' })
  @ApiResponse({ status: 400, description: 'Cannot pause subscription' })
  pause(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() _pauseDto: PauseSubscriptionDto,
  ) {
    return this.subscriptionsService.pause(id);
  }

  @Post(':id/resume')
  @ApiOperation({ summary: 'Resume a suspended subscription' })
  @ApiResponse({ status: 200, description: 'Subscription resumed' })
  @ApiResponse({ status: 400, description: 'Cannot resume subscription' })
  resume(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() _resumeDto: ResumeSubscriptionDto,
  ) {
    return this.subscriptionsService.resume(id);
  }

  @Post(':id/renew')
  @ApiOperation({ summary: 'Manually renew a subscription' })
  @ApiResponse({ status: 200, description: 'Subscription renewed' })
  @ApiResponse({ status: 400, description: 'Cannot renew subscription' })
  renew(@Param('id', ParseUUIDPipe) id: string) {
    return this.subscriptionsService.renew(id);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: 'Delete a subscription (soft delete)' })
  @ApiResponse({ status: 204, description: 'Subscription deleted' })
  @ApiResponse({ status: 404, description: 'Subscription not found' })
  remove(@Param('id', ParseUUIDPipe) id: string) {
    return this.subscriptionsService.remove(id);
  }
}
