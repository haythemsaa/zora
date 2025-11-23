# ZORA Platform - Architecture Documentation

## 📐 Vue d'Ensemble

ZORA est une plateforme de gestion d'abonnements et de facturation construite sur une **architecture microservices** moderne, scalable et résiliente.

## 🏗️ Architecture Globale

```
┌─────────────────────────────────────────────────────────────┐
│                    External Clients                          │
│              (Browser, Mobile Apps, APIs)                    │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                     Load Balancer                            │
│                   (NGINX / AWS ALB)                          │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ▼
┌─────────────────────────────────────────────────────────────┐
│                    API Gateway (Kong)                        │
│         • Authentication & Authorization                      │
│         • Rate Limiting & Throttling                         │
│         • Request Routing                                    │
│         • API Versioning                                     │
└────────────────────────┬────────────────────────────────────┘
                         │
         ┌───────────────┴───────────────┐
         │                               │
         ▼                               ▼
┌─────────────────┐             ┌─────────────────┐
│   Frontend      │             │  Microservices  │
│   Applications  │             │   (Backend)     │
├─────────────────┤             ├─────────────────┤
│ • Admin Portal  │             │ • Subscription  │
│ • Customer      │             │ • Billing       │
│   Portal        │             │ • Payment       │
└─────────────────┘             │ • Customer      │
                                │ • Product       │
                                │ • Revenue       │
                                │ • Notification  │
                                │ • Analytics     │
                                │ • Webhook       │
                                └────────┬────────┘
                                         │
                 ┌───────────────────────┴───────────────────────┐
                 │                                               │
                 ▼                                               ▼
┌────────────────────────────────┐      ┌────────────────────────────────┐
│      Data Layer                │      │    Message Queue               │
├────────────────────────────────┤      ├────────────────────────────────┤
│ • PostgreSQL (Primary DB)      │      │ • RabbitMQ                     │
│ • Redis (Cache & Sessions)     │      │   - Event Bus                  │
│ • Elasticsearch (Search)       │      │   - Async Tasks                │
│ • MinIO (Object Storage)       │      │   - Job Queues                 │
└────────────────────────────────┘      └────────────────────────────────┘
                 │
                 ▼
┌────────────────────────────────┐
│   Monitoring & Observability   │
├────────────────────────────────┤
│ • Prometheus (Metrics)         │
│ • Grafana (Dashboards)         │
│ • ELK Stack (Logs)             │
│ • Sentry (Error Tracking)      │
└────────────────────────────────┘
```

## 🧩 Microservices Détaillés

### 1. API Gateway (Port 8000)
**Responsabilités:**
- Point d'entrée unique pour toutes les requêtes
- Authentification JWT
- Rate limiting par organisation/utilisateur
- Routing vers les microservices
- Transformation de requêtes/réponses
- CORS handling

**Stack:** Node.js, Express/Kong

### 2. Subscription Service (Port 8001)
**Responsabilités:**
- Gestion complète du cycle de vie des abonnements
- États: draft → pending → active → suspended → cancelled/expired
- Gestion des périodes d'essai
- Upgrades/downgrades
- Renouvellements automatiques
- Calcul des prochaines dates de facturation

**Données Gérées:**
- `subscriptions`
- `subscription_items` (add-ons)

**Events Émis:**
- `subscription.created`
- `subscription.activated`
- `subscription.updated`
- `subscription.cancelled`
- `subscription.renewed`
- `trial.ending_soon`
- `trial.ended`

### 3. Billing Service (Port 8002)
**Responsabilités:**
- Génération de factures
- Calculs de prorata (upgrades/downgrades)
- Application des taxes (TVA, sales tax)
- Gestion des remises et coupons
- Consolidation de factures
- E-invoicing (conformité européenne)
- Génération PDF

**Données Gérées:**
- `invoices`
- `invoice_items`
- `coupons`

**Events Consommés:**
- `subscription.activated`
- `subscription.renewed`
- `subscription.updated`

**Events Émis:**
- `invoice.created`
- `invoice.finalized`
- `invoice.paid`
- `invoice.voided`

### 4. Payment Service (Port 8003)
**Responsabilités:**
- Intégration PSP (Stripe, PayPal, Adyen, etc.)
- Collecte des paiements
- Gestion des méthodes de paiement
- Dunning management (échecs de paiement)
- Retry automatique intelligent
- Refunds et chargebacks
- PCI-DSS compliance

**Données Gérées:**
- `payments`
- `payment_methods`

**Events Consommés:**
- `invoice.finalized`

**Events Émis:**
- `payment.succeeded`
- `payment.failed`
- `payment.refunded`
- `payment_method.added`
- `payment_method.expired`

### 5. Customer Service (Port 8004)
**Responsabilités:**
- Gestion des clients (B2C et B2B)
- Profils clients détaillés
- Adresses (facturation, livraison)
- Segmentation et tagging
- KYC/AML basique
- Bulk import

**Données Gérées:**
- `customers`

**Events Émis:**
- `customer.created`
- `customer.updated`
- `customer.deleted`

### 6. Product Service (Port 8005)
**Responsabilités:**
- Catalogue de produits
- Plans tarifaires avec multiples modèles de pricing
- Pricing tiers (paliers)
- Feature flags par plan
- Versioning de catalogues

**Données Gérées:**
- `products`
- `plans`
- `plan_pricing_tiers`

**Events Émis:**
- `product.created`
- `plan.created`
- `plan.updated`
- `plan.archived`

### 7. Revenue Service (Port 8006)
**Responsabilités:**
- Reconnaissance des revenus (ASC 606, IFRS 15)
- Calcul revenus différés (deferred revenue)
- Revenue schedules
- Waterfall calculations
- Export comptable (FEC, SAF-T)
- Intégration ERP

**Données Gérées:**
- `revenue_schedules`
- `revenue_transactions`

**Events Consommés:**
- `invoice.paid`
- `subscription.updated`
- `subscription.cancelled`

### 8. Notification Service (Port 8007)
**Responsabilités:**
- Envoi d'emails transactionnels
- Envoi de SMS
- Push notifications
- Templates multi-langues
- Suivi de livraison
- Bounce handling

**Intégrations:**
- SendGrid / Mailgun (Email)
- Twilio (SMS)
- Firebase (Push)

**Events Consommés:**
- Tous les events pour notifications

### 9. Analytics Service (Port 8008)
**Responsabilités:**
- Calcul métriques temps réel (MRR, ARR, Churn)
- Cohortes
- Rétention
- LTV prédictif
- Rapports personnalisables
- Export données

**Métriques Calculées:**
- MRR/ARR et décomposition
- Churn rate (customers & revenue)
- Net Revenue Retention (NRR)
- Customer Lifetime Value (LTV)
- Customer Acquisition Cost (CAC)

### 10. Webhook Service (Port 8009)
**Responsabilités:**
- Gestion des webhooks sortants
- Retry avec backoff exponentiel
- Signature HMAC
- Logs de livraison
- Dead letter queue

**Données Gérées:**
- `webhooks`
- `webhook_deliveries`

## 💾 Data Layer

### PostgreSQL (Primary Database)
**Configuration:**
- Version: 15+
- Connection Pooling: PgBouncer
- Replication: Primary + 2 Replicas (read scaling)
- Backup: Point-in-time recovery (PITR)
- Partitioning: Par organization_id (multi-tenancy)

**Schema Design:**
- Multi-tenant avec isolation par organization_id
- Soft deletes (deleted_at column)
- Audit timestamps (created_at, updated_at)
- JSONB pour metadata flexible
- Indexes optimisés pour queries fréquentes

### Redis (Caching & Sessions)
**Usages:**
- Session storage
- Cache API responses (TTL: 5-60 min)
- Rate limiting counters
- Distributed locks
- Pub/Sub pour events temps réel

**Stratégie:**
- Cache-aside pattern
- TTL adaptatif selon data freshness
- Cache invalidation sur writes

### Elasticsearch (Search & Analytics)
**Indexés:**
- Customers (recherche full-text)
- Invoices
- Transactions
- Logs d'audit

**Features:**
- Full-text search multilingue
- Aggregations pour analytics
- Autocomplete
- Faceted search

### MinIO (Object Storage)
**Stockage:**
- Factures PDF
- Exports CSV/Excel
- Documents attachés
- Logos organisations

**Configuration:**
- S3-compatible API
- Versioning activé
- Lifecycle policies pour archivage

## 📨 Event-Driven Architecture

### Message Queue: RabbitMQ

**Exchanges:**
- `subscription.events` (topic)
- `billing.events` (topic)
- `payment.events` (topic)
- `customer.events` (topic)

**Queues:**
- Service-specific queues pour consumer
- Dead letter queues pour échecs
- Priority queues pour events critiques

**Patterns:**
- Publish/Subscribe
- Work Queues (jobs async)
- RPC (remote procedure calls)

**Event Flow Example:**
```
Subscription Service                  Billing Service
       │                                    │
       │─── subscription.activated ────────▶│
       │                                    │
       │                            Generate Invoice
       │                                    │
       │◀──── invoice.created ──────────────│
       │                                    │
                                            │
                                    Payment Service
                                            │
                                    Charge Customer
                                            │
       │◀──── payment.succeeded ────────────│
       │                                    │
       │                            Update Subscription
```

## 🔐 Security Architecture

### Authentication & Authorization

**JWT Tokens:**
```json
{
  "sub": "user_id",
  "org": "organization_id",
  "role": "admin",
  "permissions": ["subscriptions:read", "customers:write"],
  "exp": 1234567890
}
```

**Permission System:**
- Resource-based permissions
- Role-Based Access Control (RBAC)
- Fine-grained permissions par API endpoint
- Organization-level isolation

### Data Security

**Encryption:**
- At rest: AES-256 (database)
- In transit: TLS 1.3
- Sensitive fields: Application-level encryption

**PCI-DSS:**
- No card data stored
- Tokenization via PSP
- Secure webhooks (HMAC signature)

### Network Security

**Layers:**
1. WAF (Web Application Firewall)
2. DDoS protection
3. VPC isolation
4. Security groups restrictifs
5. Private subnets pour databases

## 📊 Monitoring & Observability

### Metrics (Prometheus)

**Business Metrics:**
- Active subscriptions
- MRR/ARR trends
- Churn rate
- Payment success rate

**Technical Metrics:**
- Request rate, latency (p50, p95, p99)
- Error rate (4xx, 5xx)
- Database query time
- Queue depth
- Cache hit rate

### Logs (ELK Stack)

**Log Levels:**
- ERROR: Erreurs nécessitant investigation
- WARN: Problèmes potentiels
- INFO: Events métier importants
- DEBUG: Détails techniques (dev only)

**Structured Logging:**
```json
{
  "level": "info",
  "timestamp": "2024-01-01T12:00:00Z",
  "service": "subscription-service",
  "organization_id": "uuid",
  "user_id": "uuid",
  "event": "subscription.created",
  "subscription_id": "uuid",
  "duration_ms": 45
}
```

### Tracing (Distributed)

**OpenTelemetry:**
- Trace ID propagation
- Span attribution
- Cross-service traces
- Performance bottleneck identification

## 🚀 Deployment Architecture

### Kubernetes Cluster

**Namespaces:**
- `zora-production`
- `zora-staging`
- `zora-development`

**Deployments:**
- Each microservice: 3 replicas minimum
- HorizontalPodAutoscaler (HPA)
  - CPU threshold: 70%
  - Memory threshold: 80%
  - Min replicas: 3
  - Max replicas: 20

**Services:**
- ClusterIP pour communication inter-services
- LoadBalancer pour API Gateway

**Ingress:**
- NGINX Ingress Controller
- TLS termination
- Path-based routing

### CI/CD Pipeline

**Stages:**
1. **Build** (GitHub Actions)
   - Lint
   - Type check
   - Unit tests
   - Build Docker images

2. **Test** (Staging)
   - Integration tests
   - E2E tests
   - Performance tests
   - Security scan

3. **Deploy** (Production)
   - Blue/Green deployment
   - Rolling updates
   - Canary releases (10% → 50% → 100%)
   - Automatic rollback on errors

## 🔄 Scalability Strategy

### Horizontal Scaling

**Auto-scaling Triggers:**
- CPU > 70%
- Memory > 80%
- Request rate > 1000 req/s
- Queue depth > 1000 messages

**Database Scaling:**
- Read replicas pour scaling lecture
- Connection pooling (PgBouncer)
- Query optimization
- Partitioning par organization_id

### Vertical Scaling

**Resource Allocation:**
```yaml
resources:
  requests:
    memory: "512Mi"
    cpu: "250m"
  limits:
    memory: "2Gi"
    cpu: "1000m"
```

### Caching Strategy

**Multi-level Cache:**
1. Application cache (in-memory)
2. Redis cache (distributed)
3. CDN cache (static assets)

## 🔧 Resilience Patterns

### Circuit Breaker
- Open après 5 échecs consécutifs
- Half-open après 30 secondes
- Close si 3 succès consécutifs

### Retry avec Backoff
```
Attempt 1: immediate
Attempt 2: 2 seconds
Attempt 3: 4 seconds
Attempt 4: 8 seconds
Max attempts: 4
```

### Timeouts
- API calls: 30 seconds
- Database queries: 5 seconds
- External APIs: 10 seconds

### Health Checks
```yaml
livenessProbe:
  httpGet:
    path: /health/liveness
    port: 8000
  initialDelaySeconds: 30
  periodSeconds: 10

readinessProbe:
  httpGet:
    path: /health/readiness
    port: 8000
  initialDelaySeconds: 10
  periodSeconds: 5
```

## 📈 Performance Targets

### SLOs (Service Level Objectives)

| Metric | Target |
|--------|--------|
| Uptime | 99.9% (43 minutes/month downtime) |
| API Latency (p95) | < 200ms |
| API Latency (p99) | < 500ms |
| Error Rate | < 0.1% |
| Data Durability | 99.999999999% (11 nines) |

### Load Testing Results

**Expected Load:**
- 10,000 organizations
- 1M customers
- 5M subscriptions
- 100M invoices/year
- 10,000 req/s peak

**Tested Capacity:**
- 50,000 req/s sustained
- 100,000 req/s burst (5 minutes)

## 🔄 Disaster Recovery

### Backup Strategy

**PostgreSQL:**
- Continuous WAL archiving
- Daily full backups
- Retention: 30 days
- RTO: 1 hour
- RPO: 5 minutes

**Recovery Procedures:**
1. Promote replica to primary
2. Restore from backup si nécessaire
3. Update DNS
4. Verify data integrity

### High Availability

**Database:**
- Primary + 2 sync replicas
- Automatic failover (< 30 seconds)

**Services:**
- Multi-AZ deployment
- Load balancing avec health checks
- Auto-recovery des pods

## 📚 Références

- [Microservices Patterns](https://microservices.io/patterns/)
- [12-Factor App](https://12factor.net/)
- [Kubernetes Best Practices](https://kubernetes.io/docs/concepts/configuration/overview/)
- [PostgreSQL High Availability](https://www.postgresql.org/docs/current/high-availability.html)

---

**Version:** 1.0
**Last Updated:** 2024-01-01
**Maintainer:** ZORA Architecture Team
