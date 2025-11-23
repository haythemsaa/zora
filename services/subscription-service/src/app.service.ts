import { Injectable } from '@nestjs/common';

@Injectable()
export class AppService {
  getInfo() {
    return {
      service: 'subscription-service',
      version: '1.0.0',
      description: 'Subscription lifecycle management service',
      status: 'running',
      timestamp: new Date().toISOString(),
    };
  }
}
