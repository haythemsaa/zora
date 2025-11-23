#!/bin/bash

# ================================================================
# ZORA Platform - Setup Script
# ================================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logo
echo -e "${BLUE}"
cat << "EOF"
╔══════════════════════════════════════════════════════════╗
║                                                          ║
║   ███████╗ ██████╗ ██████╗  █████╗                      ║
║   ╚══███╔╝██╔═══██╗██╔══██╗██╔══██╗                     ║
║     ███╔╝ ██║   ██║██████╔╝███████║                     ║
║    ███╔╝  ██║   ██║██╔══██╗██╔══██║                     ║
║   ███████╗╚██████╔╝██║  ██║██║  ██║                     ║
║   ╚══════╝ ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝                     ║
║                                                          ║
║   Subscription & Billing Management Platform            ║
║   Setup Script v1.0                                      ║
║                                                          ║
╚══════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}\n"

# Functions
log_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

log_success() {
    echo -e "${GREEN}✓${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

log_error() {
    echo -e "${RED}✗${NC} $1"
}

check_command() {
    if command -v $1 &> /dev/null; then
        log_success "$1 is installed"
        return 0
    else
        log_error "$1 is NOT installed"
        return 1
    fi
}

# ================================================================
# Check Prerequisites
# ================================================================

log_info "Checking prerequisites..."
echo ""

ALL_OK=true

if ! check_command node; then
    log_warning "Please install Node.js >= 18.0.0 from https://nodejs.org"
    ALL_OK=false
fi

if ! check_command pnpm; then
    log_warning "Please install pnpm: npm install -g pnpm"
    ALL_OK=false
fi

if ! check_command docker; then
    log_warning "Please install Docker from https://docker.com"
    ALL_OK=false
fi

if ! check_command docker-compose; then
    log_warning "Please install Docker Compose"
    ALL_OK=false
fi

if ! check_command git; then
    log_warning "Please install Git"
    ALL_OK=false
fi

echo ""

if [ "$ALL_OK" = false ]; then
    log_error "Some prerequisites are missing. Please install them and run this script again."
    exit 1
fi

log_success "All prerequisites are installed!"
echo ""

# ================================================================
# Setup Environment
# ================================================================

log_info "Setting up environment..."

if [ ! -f .env ]; then
    log_info "Creating .env file from .env.example..."
    cp .env.example .env
    log_success ".env file created"
else
    log_warning ".env file already exists, skipping"
fi

echo ""

# ================================================================
# Install Dependencies
# ================================================================

log_info "Installing dependencies (this may take a few minutes)..."
pnpm install
log_success "Dependencies installed!"
echo ""

# ================================================================
# Start Infrastructure
# ================================================================

log_info "Starting infrastructure services (PostgreSQL, Redis, RabbitMQ, etc.)..."
docker-compose up -d postgres redis rabbitmq elasticsearch minio prometheus grafana

log_info "Waiting for services to be ready..."
sleep 10

log_success "Infrastructure services started!"
echo ""

# ================================================================
# Initialize Database
# ================================================================

log_info "Initializing database..."

# Wait for PostgreSQL to be ready
MAX_TRIES=30
TRIES=0
until docker exec zora-postgres pg_isready -U postgres &> /dev/null || [ $TRIES -eq $MAX_TRIES ]; do
    log_info "Waiting for PostgreSQL to be ready... ($TRIES/$MAX_TRIES)"
    sleep 2
    TRIES=$((TRIES+1))
done

if [ $TRIES -eq $MAX_TRIES ]; then
    log_error "PostgreSQL failed to start"
    exit 1
fi

log_success "PostgreSQL is ready!"

# Load demo data
log_info "Loading demo data..."
docker exec -i zora-postgres psql -U postgres -d zora < database/seeds/01-demo-data.sql &> /dev/null
log_success "Demo data loaded!"
echo ""

# ================================================================
# Build Services
# ================================================================

read -p "Do you want to build all services now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    log_info "Building all services..."
    pnpm run build
    log_success "All services built!"
    echo ""
fi

# ================================================================
# Summary
# ================================================================

echo -e "${GREEN}"
cat << "EOF"
╔══════════════════════════════════════════════════════════╗
║                    ✓ Setup Complete!                     ║
╚══════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo -e "${BLUE}🚀 Quick Start:${NC}"
echo ""
echo "1. Start all services:"
echo "   ${YELLOW}pnpm run dev${NC}"
echo ""
echo "2. Or start individual services:"
echo "   ${YELLOW}cd services/subscription-service && pnpm run dev${NC}"
echo "   ${YELLOW}cd frontend/admin-portal && pnpm run dev${NC}"
echo ""
echo -e "${BLUE}📊 Access Points:${NC}"
echo ""
echo "  • Admin Portal:         http://localhost:3000"
echo "  • Customer Portal:      http://localhost:3001"
echo "  • Subscription API:     http://localhost:8001/docs"
echo "  • Customer API:         http://localhost:8004/docs"
echo "  • RabbitMQ UI:          http://localhost:15672 (guest/guest)"
echo "  • MinIO Console:        http://localhost:9001 (minioadmin/minioadmin)"
echo "  • Grafana:              http://localhost:3002 (admin/admin)"
echo ""
echo -e "${BLUE}📚 Documentation:${NC}"
echo ""
echo "  • Quick Start:          docs/guides/QUICK_START.md"
echo "  • Full Specs:           CAHIER_DES_CHARGES.md"
echo "  • Contributing:         CONTRIBUTING.md"
echo ""
echo -e "${BLUE}🧪 Demo Credentials:${NC}"
echo ""
echo "  • Organization ID:      00000000-0000-0000-0000-000000000001"
echo "  • Demo Email:           admin@demo.com"
echo "  • Database:             postgres/postgres"
echo ""
echo -e "${GREEN}Happy coding! 🎉${NC}"
echo ""
