#!/bin/bash

# ZORA - Microservices Generator Script
# This script generates the basic structure for all microservices

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Services configuration
declare -A SERVICES
SERVICES=(
  ["api-gateway"]="8000:API Gateway service"
  ["billing-service"]="8002:Billing engine service"
  ["payment-service"]="8003:Payment processing service"
  ["customer-service"]="8004:Customer management service"
  ["product-service"]="8005:Product catalog service"
  ["revenue-service"]="8006:Revenue recognition service"
  ["notification-service"]="8007:Notification service"
  ["analytics-service"]="8008:Analytics and reporting service"
  ["webhook-service"]="8009:Webhook delivery service"
)

echo -e "${GREEN}🚀 ZORA Microservices Generator${NC}"
echo -e "${GREEN}================================${NC}\n"

# Function to create service structure
create_service() {
  local service_name=$1
  local service_port=$2
  local service_desc=$3
  local service_dir="services/${service_name}"

  echo -e "${YELLOW}📦 Creating ${service_name}...${NC}"

  # Create directories
  mkdir -p "${service_dir}/src/"{config,modules,common/{guards,interceptors,filters,decorators}}

  # Create package.json
  cat > "${service_dir}/package.json" <<EOF
{
  "name": "@zora/${service_name}",
  "version": "1.0.0",
  "description": "${service_desc}",
  "author": "ZORA Team",
  "private": true,
  "license": "MIT",
  "scripts": {
    "build": "nest build",
    "format": "prettier --write \"src/**/*.ts\"",
    "start": "nest start",
    "dev": "nest start --watch",
    "start:debug": "nest start --debug --watch",
    "start:prod": "node dist/main",
    "lint": "eslint \"{src,apps,libs,test}/**/*.ts\" --fix",
    "test": "jest",
    "test:watch": "jest --watch",
    "test:cov": "jest --coverage",
    "typecheck": "tsc --noEmit"
  },
  "dependencies": {
    "@nestjs/common": "^10.3.0",
    "@nestjs/config": "^3.1.1",
    "@nestjs/core": "^10.3.0",
    "@nestjs/platform-express": "^10.3.0",
    "@nestjs/swagger": "^7.1.17",
    "@nestjs/typeorm": "^10.0.1",
    "class-transformer": "^0.5.1",
    "class-validator": "^0.14.0",
    "pg": "^8.11.3",
    "reflect-metadata": "^0.1.14",
    "rxjs": "^7.8.1",
    "typeorm": "^0.3.19"
  },
  "devDependencies": {
    "@nestjs/cli": "^10.2.1",
    "@nestjs/testing": "^10.3.0",
    "@types/node": "^20.10.5",
    "typescript": "^5.3.3"
  }
}
EOF

  # Create tsconfig.json
  cat > "${service_dir}/tsconfig.json" <<EOF
{
  "compilerOptions": {
    "module": "commonjs",
    "declaration": true,
    "removeComments": true,
    "emitDecoratorMetadata": true,
    "experimentalDecorators": true,
    "allowSyntheticDefaultImports": true,
    "target": "ES2021",
    "sourceMap": true,
    "outDir": "./dist",
    "baseUrl": "./",
    "incremental": true,
    "skipLibCheck": true,
    "strictNullChecks": true,
    "paths": {
      "@/*": ["src/*"]
    }
  }
}
EOF

  # Create nest-cli.json
  cat > "${service_dir}/nest-cli.json" <<EOF
{
  "\$schema": "https://json.schemastore.org/nest-cli",
  "collection": "@nestjs/schematics",
  "sourceRoot": "src"
}
EOF

  # Create Dockerfile
  cat > "${service_dir}/Dockerfile" <<EOF
FROM node:18-alpine AS builder
RUN npm install -g pnpm
WORKDIR /app
COPY package.json pnpm-lock.yaml* ./
RUN pnpm install --frozen-lockfile
COPY . .
RUN pnpm run build

FROM node:18-alpine
RUN npm install -g pnpm
WORKDIR /app
COPY package.json pnpm-lock.yaml* ./
RUN pnpm install --prod --frozen-lockfile
COPY --from=builder /app/dist ./dist
EXPOSE ${service_port}
CMD ["node", "dist/main"]
EOF

  # Create main.ts
  cat > "${service_dir}/src/main.ts" <<EOF
import { NestFactory } from '@nestjs/core';
import { ValidationPipe } from '@nestjs/common';
import { SwaggerModule, DocumentBuilder } from '@nestjs/swagger';
import { AppModule } from './app.module';

async function bootstrap() {
  const app = await NestFactory.create(AppModule);

  app.setGlobalPrefix('api');
  app.enableCors();

  app.useGlobalPipes(
    new ValidationPipe({
      whitelist: true,
      transform: true,
    }),
  );

  const config = new DocumentBuilder()
    .setTitle('ZORA ${service_name}')
    .setDescription('${service_desc}')
    .setVersion('1.0')
    .addBearerAuth()
    .build();

  const document = SwaggerModule.createDocument(app, config);
  SwaggerModule.setup('docs', app, document);

  await app.listen(${service_port});
  console.log(\`🚀 ${service_name} running on: http://localhost:${service_port}\`);
}

bootstrap();
EOF

  # Create app.module.ts
  cat > "${service_dir}/src/app.module.ts" <<EOF
import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { TypeOrmModule } from '@nestjs/typeorm';
import { AppController } from './app.controller';
import { AppService } from './app.service';

@Module({
  imports: [
    ConfigModule.forRoot({ isGlobal: true }),
    TypeOrmModule.forRoot({
      type: 'postgres',
      url: process.env.DATABASE_URL,
      autoLoadEntities: true,
      synchronize: process.env.NODE_ENV === 'development',
    }),
  ],
  controllers: [AppController],
  providers: [AppService],
})
export class AppModule {}
EOF

  # Create app.controller.ts
  cat > "${service_dir}/src/app.controller.ts" <<EOF
import { Controller, Get } from '@nestjs/common';
import { ApiTags } from '@nestjs/swagger';
import { AppService } from './app.service';

@ApiTags('app')
@Controller()
export class AppController {
  constructor(private readonly appService: AppService) {}

  @Get()
  getInfo() {
    return this.appService.getInfo();
  }

  @Get('health')
  health() {
    return { status: 'ok', service: '${service_name}' };
  }
}
EOF

  # Create app.service.ts
  cat > "${service_dir}/src/app.service.ts" <<EOF
import { Injectable } from '@nestjs/common';

@Injectable()
export class AppService {
  getInfo() {
    return {
      service: '${service_name}',
      version: '1.0.0',
      description: '${service_desc}',
      status: 'running',
    };
  }
}
EOF

  # Create README.md
  cat > "${service_dir}/README.md" <<EOF
# ${service_name}

${service_desc}

## Port

${service_port}

## Development

\`\`\`bash
pnpm install
pnpm run dev
\`\`\`

## API Documentation

http://localhost:${service_port}/docs
EOF

  echo -e "${GREEN}✅ ${service_name} created successfully${NC}\n"
}

# Create all services
for service in "${!SERVICES[@]}"; do
  IFS=':' read -r port description <<< "${SERVICES[$service]}"
  create_service "$service" "$port" "$description"
done

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}✅ All services created successfully!${NC}"
echo -e "${YELLOW}Next steps:${NC}"
echo -e "  1. cd services/<service-name>"
echo -e "  2. pnpm install"
echo -e "  3. pnpm run dev"
