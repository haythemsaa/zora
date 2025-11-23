import { Injectable } from '@nestjs/common';

@Injectable()
export class AppService {
  getInfo() {
    return {
      service: 'customer-service',
      version: '1.0.0',
      description: 'Customer management service',
      status: 'running',
    };
  }
}
