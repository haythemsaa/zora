import { Injectable } from '@nestjs/common';

@Injectable()
export class AppService {
  getInfo() {
    return {
      service: 'analytics-service',
      version: '1.0.0',
      description: 'Analytics and reporting service',
      status: 'running',
    };
  }
}
