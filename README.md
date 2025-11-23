# ZORA - Subscription & Billing Management Platform

**A comprehensive subscription and recurring billing platform for European and Tunisian markets.**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![Node.js Version](https://img.shields.io/badge/node-%3E%3D18.0.0-brightgreen)](https://nodejs.org/)
[![TypeScript](https://img.shields.io/badge/TypeScript-5.0+-blue)](https://www.typescriptlang.org/)

## 🎯 Overview

ZORA is an enterprise-grade SaaS platform designed to manage subscription lifecycles, recurring billing, and revenue recognition with native support for European and Tunisian compliance requirements.

### Key Features

- 📊 **Complete Subscription Management** - Full lifecycle from trial to renewal
- 💰 **Flexible Billing Models** - Recurring, usage-based, and hybrid pricing
- 🌍 **Multi-Market Support** - Europe (GDPR, VAT, e-invoicing) + Tunisia (local compliance)
- 💳 **40+ Payment Methods** - Stripe, Adyen, PayPal, Flouci, D17, Clictopay
- 📈 **Revenue Recognition** - ASC 606 & IFRS 15 compliant
- 🔐 **Enterprise Security** - PCI-DSS, ISO 27001, SOC 2 ready
- 🌐 **Multi-language** - FR, EN, AR, DE, IT, ES
- 💱 **Multi-currency** - EUR, TND, USD, GBP, CHF
- 📊 **Advanced Analytics** - MRR, ARR, Churn, LTV, NRR metrics
- 🔌 **REST API** - Complete API with SDKs and webhooks

## 🏗️ Architecture

### Microservices Architecture

```
┌─────────────────────────────────────────────────┐
│              API Gateway (Kong)                 │
└─────────────────────────────────────────────────┘
                      │
        ├─────────────┼─────────────┤
        │             │             │
┌───────▼──────┐ ┌───▼────────┐ ┌─▼──────────┐
│ Subscription │ │  Billing   │ │  Payment   │
│   Service    │ │  Service   │ │  Service   │
└──────────────┘ └────────────┘ └────────────┘
        │             │             │
┌───────▼──────┐ ┌───▼────────┐ ┌─▼──────────┐
│   Product    │ │  Revenue   │ │  Customer  │
│   Service    │ │  Service   │ │  Service   │
└──────────────┘ └────────────┘ └────────────┘
        │             │             │
┌───────▼──────┐ ┌───▼────────┐ ┌─▼──────────┐
│ Notification │ │ Analytics  │ │  Webhook   │
│   Service    │ │  Service   │ │  Service   │
└──────────────┘ └────────────┘ └────────────┘
```

### Tech Stack

**Backend:**
- Framework: NestJS (Node.js + TypeScript)
- Database: PostgreSQL 15+
- Cache: Redis 7+
- Message Queue: RabbitMQ
- Search: Elasticsearch 8+

**Frontend:**
- Framework: React 18+ with TypeScript
- State Management: Redux Toolkit
- UI Library: Material-UI (MUI)
- API Client: React Query
- Charts: Recharts

**Infrastructure:**
- Container: Docker
- Orchestration: Kubernetes
- Cloud: AWS / Azure / OVH
- CI/CD: GitHub Actions
- Monitoring: Prometheus + Grafana
- Logging: ELK Stack

## 📁 Project Structure

```
zora/
├── services/                    # Microservices
│   ├── api-gateway/            # Kong/Express API Gateway
│   ├── subscription-service/   # Subscription lifecycle management
│   ├── billing-service/        # Billing engine
│   ├── payment-service/        # Payment processing
│   ├── customer-service/       # Customer & account management
│   ├── product-service/        # Product catalog & pricing
│   ├── revenue-service/        # Revenue recognition
│   ├── notification-service/   # Email, SMS, webhooks
│   ├── analytics-service/      # Metrics & reporting
│   └── webhook-service/        # Webhook delivery
│
├── frontend/
│   ├── admin-portal/           # Admin dashboard (React)
│   └── customer-portal/        # Customer self-service (React)
│
├── shared/                     # Shared code
│   ├── types/                  # TypeScript types
│   ├── utils/                  # Utility functions
│   ├── constants/              # Constants & enums
│   └── interfaces/             # Shared interfaces
│
├── infrastructure/
│   ├── kubernetes/             # K8s manifests
│   ├── terraform/              # Infrastructure as Code
│   ├── docker/                 # Dockerfiles
│   └── monitoring/             # Monitoring configs
│
├── database/
│   ├── migrations/             # Database migrations
│   ├── seeds/                  # Seed data
│   └── schemas/                # Database schemas
│
└── docs/
    ├── api/                    # API documentation
    ├── architecture/           # Architecture diagrams
    └── guides/                 # Developer guides
```

## 🚀 Quick Start

### Prerequisites

- Node.js >= 18.0.0
- Docker & Docker Compose
- PostgreSQL 15+
- Redis 7+
- pnpm (recommended) or npm

### Installation

1. **Clone the repository**

```bash
git clone https://github.com/your-org/zora.git
cd zora
```

2. **Install dependencies**

```bash
pnpm install
```

3. **Setup environment variables**

```bash
cp .env.example .env
# Edit .env with your configuration
```

4. **Start infrastructure services**

```bash
docker-compose up -d postgres redis rabbitmq elasticsearch
```

5. **Run database migrations**

```bash
pnpm run migrate
```

6. **Start all services (development)**

```bash
pnpm run dev
```

7. **Access the applications**

- Admin Portal: http://localhost:3000
- Customer Portal: http://localhost:3001
- API Gateway: http://localhost:8000
- API Documentation: http://localhost:8000/docs

## 🔧 Development

### Running Individual Services

```bash
# Start a specific service
pnpm run dev:service --filter=subscription-service

# Build a service
pnpm run build --filter=billing-service

# Run tests
pnpm run test --filter=payment-service
```

### Running Frontend Applications

```bash
# Admin Portal
cd frontend/admin-portal
pnpm run dev

# Customer Portal
cd frontend/customer-portal
pnpm run dev
```

### Database Management

```bash
# Create a new migration
pnpm run migration:create --name=add_subscriptions_table

# Run migrations
pnpm run migrate

# Rollback migration
pnpm run migrate:rollback

# Seed database
pnpm run seed
```

### Testing

```bash
# Run all tests
pnpm run test

# Run tests with coverage
pnpm run test:coverage

# Run e2e tests
pnpm run test:e2e

# Run tests in watch mode
pnpm run test:watch
```

### Linting & Formatting

```bash
# Lint code
pnpm run lint

# Fix linting issues
pnpm run lint:fix

# Format code
pnpm run format
```

## 🐳 Docker Deployment

### Build all services

```bash
docker-compose build
```

### Start all services

```bash
docker-compose up -d
```

### View logs

```bash
docker-compose logs -f
```

### Stop all services

```bash
docker-compose down
```

## ☸️ Kubernetes Deployment

### Prerequisites

- kubectl configured
- Kubernetes cluster (EKS, AKS, GKE, or local minikube)

### Deploy to Kubernetes

```bash
# Create namespace
kubectl create namespace zora

# Apply configurations
kubectl apply -f infrastructure/kubernetes/

# Check deployment status
kubectl get pods -n zora

# View service logs
kubectl logs -f deployment/subscription-service -n zora
```

## 📊 Monitoring & Logging

### Prometheus Metrics

Access Prometheus: http://localhost:9090

### Grafana Dashboards

Access Grafana: http://localhost:3001
- Default credentials: admin/admin

### Kibana Logs

Access Kibana: http://localhost:5601

## 🔐 Security

### Authentication

- JWT-based authentication
- OAuth 2.0 support
- Multi-factor authentication (MFA)
- SSO integration (SAML 2.0)

### Authorization

- Role-Based Access Control (RBAC)
- Granular permissions
- Tenant isolation (multi-tenancy)

### Data Protection

- Encryption at rest (AES-256)
- Encryption in transit (TLS 1.3)
- PCI-DSS compliant payment handling
- GDPR compliant data processing

## 🌍 Localization

### Supported Languages

- 🇫🇷 French (Français)
- 🇬🇧 English
- 🇹🇳 Arabic (العربية)
- 🇩🇪 German (Deutsch)
- 🇮🇹 Italian (Italiano)
- 🇪🇸 Spanish (Español)

### Supported Currencies

- EUR (Euro)
- TND (Tunisian Dinar)
- USD (US Dollar)
- GBP (British Pound)
- CHF (Swiss Franc)

### Tax Compliance

**Europe:**
- EU VAT handling
- OSS (One Stop Shop)
- Reverse charge B2B
- E-invoicing (Peppol, Factur-X, FatturaPA)

**Tunisia:**
- Tunisian VAT (19%, 13%, 7%)
- Local invoicing requirements
- Integration with DGI (tax authority)

## 📚 Documentation

- [API Documentation](./docs/api/README.md)
- [Architecture Guide](./docs/architecture/README.md)
- [Developer Guide](./docs/guides/developer-guide.md)
- [Deployment Guide](./docs/guides/deployment-guide.md)
- [Contributing Guide](./CONTRIBUTING.md)
- [Full Specifications](./CAHIER_DES_CHARGES.md)

## 🗺️ Roadmap

### Phase 1: Foundations (Months 1-3) ✅

- [x] Project setup & architecture
- [ ] Core microservices
- [ ] Database schemas
- [ ] API Gateway
- [ ] Basic authentication
- [ ] Customer management
- [ ] Product catalog
- [ ] Basic recurring billing

### Phase 2: Advanced Billing (Months 4-6)

- [ ] Usage-based billing
- [ ] Tiered & volume pricing
- [ ] Proration engine
- [ ] Payment integrations (Stripe, PayPal)
- [ ] Dunning management
- [ ] Tax calculation engine
- [ ] E-invoicing (Europe)

### Phase 3: Compliance & Localization (Months 7-9)

- [ ] GDPR features
- [ ] Tunisian tax compliance
- [ ] Tunisian payment gateways (Flouci, D17, Clictopay)
- [ ] Multi-language UI
- [ ] Multi-currency support
- [ ] Exchange rate handling

### Phase 4: Revenue & Analytics (Months 10-12)

- [ ] Revenue recognition (ASC 606, IFRS 15)
- [ ] Revenue schedules
- [ ] Analytics engine
- [ ] Real-time dashboards (MRR, Churn, LTV)
- [ ] Custom reports
- [ ] ERP exports

### Phase 5: Customer Portal (Months 13-15)

- [ ] Self-service portal
- [ ] Subscription management
- [ ] Payment method management
- [ ] Invoice history
- [ ] Usage dashboard
- [ ] White-label customization

### Phase 6: Integrations (Months 16-18)

- [ ] CRM integrations (Salesforce, HubSpot)
- [ ] ERP integrations (SAP, NetSuite)
- [ ] E-commerce (Shopify, WooCommerce)
- [ ] SDKs (JS, Python, PHP, Java, .NET)
- [ ] Zapier integration
- [ ] Marketplace

### Phase 7: AI & Automation (Months 19-21)

- [ ] Churn prediction
- [ ] Dynamic pricing recommendations
- [ ] Automated retention workflows
- [ ] Usage forecasting
- [ ] Anomaly detection

### Phase 8: Scale & Optimization (Months 22-24)

- [ ] Performance optimization
- [ ] Database sharding
- [ ] Caching optimization
- [ ] Load testing
- [ ] SOC 2 Type II certification
- [ ] ISO 27001 certification

## 🤝 Contributing

We welcome contributions! Please see our [Contributing Guide](./CONTRIBUTING.md) for details.

### Development Workflow

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](./LICENSE) file for details.

## 👥 Team

- **Project Lead:** [Your Name]
- **Backend Team:** TBD
- **Frontend Team:** TBD
- **DevOps Team:** TBD

## 📞 Support

- **Documentation:** https://docs.zora-platform.com
- **Email:** support@zora-platform.com
- **Discord:** https://discord.gg/zora
- **Twitter:** [@ZoraPlatform](https://twitter.com/ZoraPlatform)

## 🙏 Acknowledgments

- Inspired by Zuora, Chargebee, and Stripe Billing
- Built with NestJS, React, and PostgreSQL
- Thanks to all contributors!

---

**Made with ❤️ for the European and Tunisian markets**
