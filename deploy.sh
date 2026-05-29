#!/bin/bash
# PASYAKIN SYSTEM - Production Deployment Script
# ===============================================
# Deploys the full stack with nginx + SSL via Docker Compose.
#
# Prerequisites:
#   - .env file configured (DOMAIN, RAILS_MASTER_KEY, etc.)
#   - SSL certificates obtained (run ./init-letsencrypt.sh first)
#   - Ports 80 and 443 are accessible
#
# Usage: ./deploy.sh

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info()  { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

if [ ! -f .env ]; then
    log_warn ".env file not found. Copying from .env.example..."
    cp .env.example .env
    log_error "Please update .env with your configuration before deploying."
    exit 1
fi

set -a
source .env
set +a

if [ -z "$DOMAIN" ]; then
    log_warn "DOMAIN is not set in .env. SSL may not work correctly."
fi

if [ -z "$RAILS_MASTER_KEY" ]; then
    log_info "Generating RAILS_MASTER_KEY..."
    RAILS_MASTER_KEY=$(openssl rand -hex 32)
    sed -i.bak "s/RAILS_MASTER_KEY=your_rails_master_key_here/$RAILS_MASTER_KEY/" .env && rm -f .env.bak 2>/dev/null || true
fi

if [ -z "$SECRET_KEY_BASE" ]; then
    log_info "Generating SECRET_KEY_BASE..."
    SECRET_KEY_BASE=$(openssl rand -hex 64)
    echo "SECRET_KEY_BASE=$SECRET_KEY_BASE" >> .env
fi

log_info "Stopping existing containers..."
docker compose -f docker-compose.prod.yml down

log_info "Building Docker images (this may take a while)..."
docker compose -f docker-compose.prod.yml build

log_info "Running database migrations..."
docker compose -f docker-compose.prod.yml run --rm web bin/rails db:migrate

log_info "Starting services..."
docker compose -f docker-compose.prod.yml up -d

log_info "Waiting for services..."
sleep 10

COMPOSE_FILE="docker-compose.prod.yml"
HEALTH_URL="http://localhost:3000/up"

log_info "Checking application health..."
if docker compose -f $COMPOSE_FILE exec -T web curl -sf http://localhost:3000/up > /dev/null 2>&1; then
    log_info "✅ Deployment successful!"
    log_info "Application is running at https://${DOMAIN:-localhost}"
else
    log_warn "Direct health check failed, checking via nginx..."
    sleep 5
    if curl -sf http://localhost/up > /dev/null 2>&1; then
        log_info "✅ Deployment successful!"
        log_info "Application is running at https://${DOMAIN:-localhost}"
    else
        log_error "Health check failed. Check logs:"
        log_error "  docker compose -f docker-compose.prod.yml logs nginx"
        log_error "  docker compose -f docker-compose.prod.yml logs web"
        exit 1
    fi
fi

echo ""
log_info "Running containers:"
docker compose -f docker-compose.prod.yml ps

echo ""
log_info "Useful commands:"
echo "  View logs:     docker compose -f docker-compose.prod.yml logs -f"
echo "  Stop:          docker compose -f docker-compose.prod.yml down"
echo "  Restart:       docker compose -f docker-compose.prod.yml restart"
echo "  Rails console: docker compose -f docker-compose.prod.yml run --rm web bin/rails c"
echo "  DB console:    docker compose -f docker-compose.prod.yml exec postgres psql -U pasyakin"
echo "  SSL renewal:   docker compose -f docker-compose.prod.yml run --rm certbot renew"
