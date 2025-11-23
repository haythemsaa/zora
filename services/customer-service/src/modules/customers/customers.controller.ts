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
} from '@nestjs/common';
import {
  ApiTags,
  ApiOperation,
  ApiResponse,
  ApiBearerAuth,
  ApiQuery,
} from '@nestjs/swagger';
import { CustomersService } from './customers.service';
import { CreateCustomerDto } from './dto/create-customer.dto';
import { UpdateCustomerDto } from './dto/update-customer.dto';
import { CustomerType } from './entities/customer.entity';

@ApiTags('customers')
@Controller({ path: 'customers', version: '1' })
@ApiBearerAuth()
export class CustomersController {
  constructor(private readonly customersService: CustomersService) {}

  @Post()
  @ApiOperation({ summary: 'Create a new customer' })
  @ApiResponse({ status: 201, description: 'Customer created successfully' })
  @ApiResponse({ status: 400, description: 'Bad request' })
  @ApiResponse({ status: 409, description: 'Customer already exists' })
  create(@Body() createDto: CreateCustomerDto) {
    // TODO: Get organizationId from JWT token
    const organizationId = '00000000-0000-0000-0000-000000000001';
    return this.customersService.create(organizationId, createDto);
  }

  @Post('bulk-import')
  @ApiOperation({ summary: 'Bulk import customers' })
  @ApiResponse({ status: 201, description: 'Bulk import completed' })
  bulkImport(@Body() customers: CreateCustomerDto[]) {
    // TODO: Get organizationId from JWT token
    const organizationId = '00000000-0000-0000-0000-000000000001';
    return this.customersService.bulkImport(organizationId, customers);
  }

  @Get()
  @ApiOperation({ summary: 'Get all customers' })
  @ApiQuery({ name: 'page', required: false, type: Number })
  @ApiQuery({ name: 'limit', required: false, type: Number })
  @ApiQuery({ name: 'search', required: false, type: String })
  @ApiQuery({ name: 'customerType', required: false, enum: CustomerType })
  @ApiQuery({ name: 'segment', required: false, type: String })
  @ApiQuery({ name: 'isActive', required: false, type: Boolean })
  @ApiResponse({ status: 200, description: 'List of customers' })
  findAll(
    @Query('page') page?: number,
    @Query('limit') limit?: number,
    @Query('search') search?: string,
    @Query('customerType') customerType?: CustomerType,
    @Query('segment') segment?: string,
    @Query('isActive') isActive?: boolean,
  ) {
    // TODO: Get organizationId from JWT token
    const organizationId = '00000000-0000-0000-0000-000000000001';
    return this.customersService.findAll(organizationId, page, limit, {
      search,
      customerType,
      segment,
      isActive,
    });
  }

  @Get('stats')
  @ApiOperation({ summary: 'Get customer statistics' })
  @ApiResponse({ status: 200, description: 'Customer statistics' })
  getStats() {
    // TODO: Get organizationId from JWT token
    const organizationId = '00000000-0000-0000-0000-000000000001';
    return this.customersService.getStats(organizationId);
  }

  @Get('segments')
  @ApiOperation({ summary: 'Get all unique segments' })
  @ApiResponse({ status: 200, description: 'List of segments' })
  getSegments() {
    // TODO: Get organizationId from JWT token
    const organizationId = '00000000-0000-0000-0000-000000000001';
    return this.customersService.getSegments(organizationId);
  }

  @Get('tags')
  @ApiOperation({ summary: 'Get all unique tags' })
  @ApiResponse({ status: 200, description: 'List of tags' })
  getTags() {
    // TODO: Get organizationId from JWT token
    const organizationId = '00000000-0000-0000-0000-000000000001';
    return this.customersService.getTags(organizationId);
  }

  @Get(':id')
  @ApiOperation({ summary: 'Get a customer by ID' })
  @ApiResponse({ status: 200, description: 'Customer found' })
  @ApiResponse({ status: 404, description: 'Customer not found' })
  findOne(@Param('id', ParseUUIDPipe) id: string) {
    return this.customersService.findOne(id);
  }

  @Patch(':id')
  @ApiOperation({ summary: 'Update a customer' })
  @ApiResponse({ status: 200, description: 'Customer updated' })
  @ApiResponse({ status: 404, description: 'Customer not found' })
  @ApiResponse({ status: 409, description: 'Email conflict' })
  update(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() updateDto: UpdateCustomerDto,
  ) {
    return this.customersService.update(id, updateDto);
  }

  @Post(':id/activate')
  @ApiOperation({ summary: 'Activate a customer' })
  @ApiResponse({ status: 200, description: 'Customer activated' })
  @ApiResponse({ status: 404, description: 'Customer not found' })
  activate(@Param('id', ParseUUIDPipe) id: string) {
    return this.customersService.activate(id);
  }

  @Post(':id/deactivate')
  @ApiOperation({ summary: 'Deactivate a customer' })
  @ApiResponse({ status: 200, description: 'Customer deactivated' })
  @ApiResponse({ status: 404, description: 'Customer not found' })
  deactivate(@Param('id', ParseUUIDPipe) id: string) {
    return this.customersService.deactivate(id);
  }

  @Post(':id/tags')
  @ApiOperation({ summary: 'Add tags to a customer' })
  @ApiResponse({ status: 200, description: 'Tags added' })
  @ApiResponse({ status: 404, description: 'Customer not found' })
  addTags(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: { tags: string[] },
  ) {
    return this.customersService.addTags(id, body.tags);
  }

  @Delete(':id/tags')
  @ApiOperation({ summary: 'Remove tags from a customer' })
  @ApiResponse({ status: 200, description: 'Tags removed' })
  @ApiResponse({ status: 404, description: 'Customer not found' })
  removeTags(
    @Param('id', ParseUUIDPipe) id: string,
    @Body() body: { tags: string[] },
  ) {
    return this.customersService.removeTags(id, body.tags);
  }

  @Delete(':id')
  @HttpCode(HttpStatus.NO_CONTENT)
  @ApiOperation({ summary: 'Delete a customer (soft delete)' })
  @ApiResponse({ status: 204, description: 'Customer deleted' })
  @ApiResponse({ status: 404, description: 'Customer not found' })
  remove(@Param('id', ParseUUIDPipe) id: string) {
    return this.customersService.remove(id);
  }
}
