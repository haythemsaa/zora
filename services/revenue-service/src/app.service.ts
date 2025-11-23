import { Injectable } from '@nestjs/common';

@Injectable()
export class AppService {
  getInfo() {
    return {
      service: 'revenue-service',
      version: '1.0.0',
      description: 'Revenue recognition service',
      status: 'running',
    };
  }
}
