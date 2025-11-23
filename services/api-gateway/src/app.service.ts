import { Injectable } from '@nestjs/common';

@Injectable()
export class AppService {
  getInfo() {
    return {
      service: 'api-gateway',
      version: '1.0.0',
      description: 'API Gateway service',
      status: 'running',
    };
  }
}
