# ZORA Platform - Quick Start Guide

Ce guide vous permettra de démarrer rapidement avec la plateforme ZORA en mode développement.

## 📋 Prérequis

Assurez-vous d'avoir installé :

- **Node.js** >= 18.0.0
- **pnpm** >= 8.0.0
- **Docker** et **Docker Compose**
- **Git**

## 🚀 Installation

### 1. Cloner le Repository

```bash
git clone https://github.com/your-org/zora.git
cd zora
```

### 2. Installer les Dépendances

```bash
pnpm install
```

Cette commande installe toutes les dépendances pour tous les services (microservices + frontend).

### 3. Configuration de l'Environnement

```bash
cp .env.example .env
```

Éditez le fichier `.env` selon vos besoins. Les valeurs par défaut fonctionnent pour le développement local.

## 🐳 Démarrage de l'Infrastructure

### Démarrer PostgreSQL, Redis, RabbitMQ, etc.

```bash
docker-compose up -d postgres redis rabbitmq elasticsearch minio
```

Vérifier que tous les conteneurs sont démarrés :

```bash
docker-compose ps
```

Vous devriez voir :
- ✅ `zora-postgres` (port 5432)
- ✅ `zora-redis` (port 6379)
- ✅ `zora-rabbitmq` (port 5672, UI: 15672)
- ✅ `zora-elasticsearch` (port 9200)
- ✅ `zora-minio` (port 9000, UI: 9001)

## 🗄️ Initialisation de la Base de Données

### Méthode 1 : Via Docker (Recommandé)

Le schéma est automatiquement chargé au démarrage de PostgreSQL depuis `database/init/`.

Pour ajouter les données de démonstration :

```bash
docker exec -i zora-postgres psql -U postgres -d zora < database/seeds/01-demo-data.sql
```

### Méthode 2 : Manuellement

```bash
# Se connecter à PostgreSQL
docker exec -it zora-postgres psql -U postgres -d zora

# Exécuter le schéma
\i /docker-entrypoint-initdb.d/01-init-schema.sql

# Sortir
\q

# Puis charger les seeds
docker exec -i zora-postgres psql -U postgres -d zora < database/seeds/01-demo-data.sql
```

## 🚀 Démarrage des Services

### Option A : Démarrer tous les services

```bash
pnpm run dev
```

Cela démarre tous les microservices et applications frontend en mode watch.

### Option B : Démarrer des services spécifiques

```bash
# Subscription Service uniquement
cd services/subscription-service
pnpm install
pnpm run dev
```

```bash
# Customer Service uniquement
cd services/customer-service
pnpm install
pnpm run dev
```

```bash
# Admin Portal uniquement
cd frontend/admin-portal
pnpm install
pnpm run dev
```

## 📊 Accès aux Services

Une fois démarrés, les services sont accessibles sur :

### Microservices

| Service | Port | URL | Documentation |
|---------|------|-----|---------------|
| **API Gateway** | 8000 | http://localhost:8000 | http://localhost:8000/docs |
| **Subscription Service** | 8001 | http://localhost:8001 | http://localhost:8001/docs |
| **Billing Service** | 8002 | http://localhost:8002 | http://localhost:8002/docs |
| **Payment Service** | 8003 | http://localhost:8003 | http://localhost:8003/docs |
| **Customer Service** | 8004 | http://localhost:8004 | http://localhost:8004/docs |
| **Product Service** | 8005 | http://localhost:8005 | http://localhost:8005/docs |
| **Revenue Service** | 8006 | http://localhost:8006 | http://localhost:8006/docs |
| **Notification Service** | 8007 | http://localhost:8007 | http://localhost:8007/docs |
| **Analytics Service** | 8008 | http://localhost:8008 | http://localhost:8008/docs |
| **Webhook Service** | 8009 | http://localhost:8009 | http://localhost:8009/docs |

### Applications Frontend

| Application | Port | URL |
|-------------|------|-----|
| **Admin Portal** | 3000 | http://localhost:3000 |
| **Customer Portal** | 3001 | http://localhost:3001 |

### Infrastructure

| Service | Port | URL | Credentials |
|---------|------|-----|-------------|
| **PostgreSQL** | 5432 | localhost:5432 | postgres/postgres |
| **RabbitMQ Management** | 15672 | http://localhost:15672 | guest/guest |
| **MinIO Console** | 9001 | http://localhost:9001 | minioadmin/minioadmin |
| **Kibana** | 5601 | http://localhost:5601 | - |
| **Grafana** | 3002 | http://localhost:3002 | admin/admin |

## 🧪 Tester les APIs

### Utiliser Swagger UI

Chaque service expose une documentation Swagger interactive :

1. Ouvrir http://localhost:8001/docs (Subscription Service)
2. Tester les endpoints directement depuis l'interface

### Utiliser cURL

#### Créer un client

```bash
curl -X POST http://localhost:8004/api/v1/customers \
  -H "Content-Type: application/json" \
  -d '{
    "customerType": "individual",
    "email": "test@example.com",
    "firstName": "Test",
    "lastName": "User",
    "phone": "+33612345678",
    "language": "fr",
    "currency": "EUR"
  }'
```

#### Obtenir la liste des clients

```bash
curl http://localhost:8004/api/v1/customers
```

#### Créer un abonnement

```bash
curl -X POST http://localhost:8001/api/v1/subscriptions \
  -H "Content-Type: application/json" \
  -d '{
    "customerId": "CUSTOMER_ID_HERE",
    "planId": "PLAN_ID_HERE",
    "startDate": "2024-01-01",
    "billingCycle": "monthly",
    "quantity": 1
  }'
```

## 📊 Données de Démonstration

Les données de démonstration incluent :

- **7 clients** (4 individuels + 3 entreprises)
  - France (EUR)
  - Tunisie (TND)
  - Allemagne (EUR)
  - USA (USD)

- **5 produits**
  - ZORA Basic
  - ZORA Professional
  - ZORA Enterprise
  - API Access
  - Premium Support

- **3 plans tarifaires**
  - Basic Monthly (49€/mois)
  - Professional Monthly (par utilisateur)
  - Enterprise Annual (sur devis)

- **4 abonnements actifs**
  - 1 en période d'essai
  - 2 actifs
  - 1 en cours d'annulation

- **3 coupons promotionnels**

### Identifiants de Test

**Organisation de démo :**
- ID: `00000000-0000-0000-0000-000000000001`
- Nom: Demo Organization
- Email: demo@zora-platform.com

**Utilisateur admin :**
- Email: admin@demo.com
- Mot de passe: (hash demo - à configurer)

## 🔍 Commandes Utiles

### Logs des services

```bash
# Voir les logs d'un service Docker
docker-compose logs -f subscription-service

# Voir tous les logs
docker-compose logs -f

# Logs infrastructure
docker-compose logs -f postgres redis rabbitmq
```

### Base de données

```bash
# Accéder à PostgreSQL
docker exec -it zora-postgres psql -U postgres -d zora

# Voir les tables
\dt

# Compter les clients
SELECT COUNT(*) FROM customers;

# Voir les abonnements actifs
SELECT * FROM subscriptions WHERE status = 'active';
```

### Rebuild services

```bash
# Rebuild un service spécifique
docker-compose build subscription-service

# Rebuild tous les services
docker-compose build

# Rebuild et redémarrer
docker-compose up -d --build
```

### Nettoyer

```bash
# Arrêter tous les conteneurs
docker-compose down

# Arrêter et supprimer les volumes (⚠️ perte de données)
docker-compose down -v

# Nettoyer les node_modules
pnpm run clean:deps
```

## 🧪 Tests

### Lancer les tests

```bash
# Tous les tests
pnpm run test

# Tests avec coverage
pnpm run test:coverage

# Tests d'un service spécifique
pnpm run test --filter=subscription-service

# Tests en mode watch
pnpm run test:watch
```

### Linting et Formatting

```bash
# Linting
pnpm run lint

# Fix linting automatique
pnpm run lint:fix

# Formatting
pnpm run format

# Type checking
pnpm run typecheck
```

## 🐛 Dépannage

### Le service ne démarre pas

1. Vérifier que les dépendances sont installées :
   ```bash
   cd services/subscription-service
   pnpm install
   ```

2. Vérifier les variables d'environnement :
   ```bash
   cat .env
   ```

3. Vérifier que PostgreSQL est accessible :
   ```bash
   docker exec -it zora-postgres pg_isready
   ```

### Erreur de connexion à la base de données

```bash
# Vérifier que PostgreSQL est démarré
docker-compose ps postgres

# Redémarrer PostgreSQL
docker-compose restart postgres

# Vérifier les logs
docker-compose logs postgres
```

### Port déjà utilisé

Si un port est déjà utilisé (ex: 5432), modifiez le `.env` ou `docker-compose.yml` :

```yaml
services:
  postgres:
    ports:
      - '5433:5432'  # Utiliser 5433 au lieu de 5432
```

### Réinitialiser la base de données

```bash
# Arrêter et supprimer le volume PostgreSQL
docker-compose down -v

# Redémarrer (schéma sera recréé)
docker-compose up -d postgres

# Recharger les seeds
docker exec -i zora-postgres psql -U postgres -d zora < database/seeds/01-demo-data.sql
```

## 📚 Prochaines Étapes

1. **Explorer l'API Swagger** : http://localhost:8001/docs
2. **Lire la documentation complète** : [docs/README.md](../README.md)
3. **Voir le cahier des charges** : [CAHIER_DES_CHARGES.md](../../CAHIER_DES_CHARGES.md)
4. **Contribuer** : [CONTRIBUTING.md](../../CONTRIBUTING.md)

## 🆘 Besoin d'Aide ?

- **Documentation** : [docs.zora-platform.com](https://docs.zora-platform.com)
- **Issues GitHub** : https://github.com/your-org/zora/issues
- **Discord** : https://discord.gg/zora
- **Email** : support@zora-platform.com

---

**Bon développement avec ZORA ! 🚀**
