import { Injectable } from '@nestjs/common';

@Injectable()
export class AppService {
  getInfo() {
    return {
      service: 'webhook-service',
      version: '1.0.0',
      description: 'Webhook delivery service',
      status: 'running',
    };
  }
}
