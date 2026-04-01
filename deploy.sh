#!/bin/bash
# PASYAKIN SYSTEM - Deployment Script
# ====================================

set -e

echo "🚀 PASYAKIN SYSTEM - Deployment Starting..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if .env exists
if [ ! -f .env ]; then
    log_warn ".env file not found. Copying from .env.example..."
    cp .env.example .env
    log_warn "Please update .env with your configuration before deploying."
    exit 1
fi

# Load environment variables
set -a
source .env
set +a

# Generate SECRET_KEY_BASE if not set
if [ -z "$SECRET_KEY_BASE" ]; then
    log_info "Generating SECRET_KEY_BASE..."
    export SECRET_KEY_BASE=$(openssl rand -hex 64)
    sed -i.bak "s/SECRET_KEY_BASE=.*/SECRET_KEY_BASE=$SECRET_KEY_BASE/" .env && rm -f .env.bak
fi

# Generate RAILS_MASTER_KEY if not set
if [ -z "$RAILS_MASTER_KEY" ]; then
    log_info "Generating RAILS_MASTER_KEY..."
    export RAILS_MASTER_KEY=$(openssl rand -hex 32)
    sed -i.bak "s/RAILS_MASTER_KEY=.*/RAILS_MASTER_KEY=$RAILS_MASTER_KEY/" .env && rm -f .env.bak
    
    # Update credentials
    if [ -f config/credentials.yml.enc ]; then
        log_warn "Existing credentials found. Backing up..."
        cp config/credentials.yml.enc config/credentials.yml.enc.backup
    fi
fi

# Stop existing containers
log_info "Stopping existing containers..."
docker compose -f docker-compose.prod.yml down

# Build containers
log_info "Building Docker containers (this may take a while)..."
docker compose -f docker-compose.prod.yml build

# Run database migrations
log_info "Running database migrations..."
docker compose -f docker-compose.prod.yml run --rm web bin/rails db:migrate

# Precompile assets (already done in Docker build, but ensure fresh)
log_info "Precompiling assets..."
docker compose -f docker-compose.prod.yml run --rm web bin/rails assets:precompile

# Start services
log_info "Starting services..."
docker compose -f docker-compose.prod.yml up -d

# Wait for services to be healthy
log_info "Waiting for services to be healthy..."
sleep 10

# Check health
log_info "Checking application health..."
if curl -f http://localhost:${WEB_PORT:-3000}/up > /dev/null 2>&1; then
    log_info "✅ Deployment successful!"
    log_info "Application is running at http://localhost:${WEB_PORT:-3000}"
else
    log_error "Application health check failed. Check logs with:"
    log_error "  docker compose -f docker-compose.prod.yml logs web"
    exit 1
fi

# Show running containers
echo ""
log_info "Running containers:"
docker compose -f docker-compose.prod.yml ps

echo ""
log_info "Useful commands:"
echo "  View logs:     docker compose -f docker-compose.prod.yml logs -f"
echo "  Stop:          docker compose -f docker-compose.prod.yml down"
echo "  Restart:       docker compose -f docker-compose.prod.yml restart"
echo "  DB console:    docker compose -f docker-compose.prod.yml exec postgres psql -U pasyakin"
