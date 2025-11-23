import { Injectable } from '@nestjs/common';

@Injectable()
export class AppService {
  getInfo() {
    return {
      service: 'product-service',
      version: '1.0.0',
      description: 'Product catalog service',
      status: 'running',
    };
  }
}
