#!/bin/bash
# PASYAKIN SYSTEM - Let's Encrypt SSL Initialization
# ===================================================
# Bootstraps SSL certificates for production deployment.
#
# Usage: ./init-letsencrypt.sh
#
# This script:
#   1. Creates dummy self-signed certs (so nginx can start)
#   2. Starts nginx container
#   3. Requests real Let's Encrypt certs via webroot
#   4. Reloads nginx with real certs
#
# Prerequisites:
#   - DOMAIN and CERTBOT_EMAIL set in .env
#   - DNS A record pointing to the server's public IP
#   - Ports 80 and 443 accessible

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[INFO]${NC} $1"; }
warn()  { echo -e "${YELLOW}[WARN]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }

if [ ! -f .env ]; then
    error ".env file not found. Copy .env.example to .env and configure it."
    exit 1
fi

set -a
source .env
set +a

if [ -z "$DOMAIN" ] || [ -z "$CERTBOT_EMAIL" ]; then
    error "DOMAIN and CERTBOT_EMAIL must be set in .env"
    exit 1
fi

COMPOSE_FILE="docker-compose.prod.yml"
PROJECT_NAME=$(basename "$PWD")

# Check if real certs already exist in the docker volume
if docker volume ls -q | grep -q "${PROJECT_NAME}_certbot_certs"; then
    if docker run --rm \
        -v "${PROJECT_NAME}_certbot_certs:/etc/letsencrypt" \
        alpine:3.20 test -f "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" 2>/dev/null; then
        info "Valid certificate for $DOMAIN already exists."
        info "To force renewal, run: docker compose -f $COMPOSE_FILE run --rm certbot renew --force-renewal"
        exit 0
    fi
fi

info "Checking DNS for $DOMAIN..."
SERVER_IP=$(curl -s https://api.ipify.org 2>/dev/null || curl -s https://ifconfig.me 2>/dev/null || echo "")
DOMAIN_IP=$(dig +short "$DOMAIN" 2>/dev/null || nslookup "$DOMAIN" 2>/dev/null | awk '/^Address: / {print $2}' || echo "")

if [ -n "$SERVER_IP" ] && [ -n "$DOMAIN_IP" ] && [ "$DOMAIN_IP" != "$SERVER_IP" ]; then
    warn "DNS for $DOMAIN resolves to $DOMAIN_IP, but this server IP is $SERVER_IP"
    warn "Point your DNS A record to $SERVER_IP before continuing."
    read -p "Continue anyway? [y/N]: " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Create dummy self-signed cert so nginx can start
info "Creating dummy self-signed certificate for bootstrap..."
CERT_PATH="certs/live/$DOMAIN"
mkdir -p "$CERT_PATH"

openssl req -x509 -nodes -newkey rsa:2048 \
    -keyout "$CERT_PATH/privkey.pem" \
    -out "$CERT_PATH/fullchain.pem" \
    -days 1 \
    -subj "/CN=$DOMAIN/O=Pasyakin System Dev/OU=IT" \
    2>/dev/null

# Copy to docker volume for nginx
info "Copying dummy certs to docker volume..."
docker compose -f "$COMPOSE_FILE" up -d nginx 2>/dev/null || true
sleep 2

# Remove dummy certs from host
rm -rf certs

info "Requesting Let's Encrypt certificate for $DOMAIN..."
docker compose -f "$COMPOSE_FILE" run --rm --no-deps \
    -e DOMAIN="$DOMAIN" \
    certbot certonly --webroot \
    --webroot-path=/var/www/certbot \
    --email "$CERTBOT_EMAIL" \
    --domain "$DOMAIN" \
    --agree-tos \
    --no-eff-email \
    --force-renewal

info "Reloading nginx with real SSL certificate..."
docker compose -f "$COMPOSE_FILE" exec nginx nginx -s reload 2>/dev/null || \
    docker compose -f "$COMPOSE_FILE" restart nginx

info "Certificate obtained successfully!"
info "Domain: $DOMAIN"
info "Email:  $CERTBOT_EMAIL"
info ""
info "Certificates auto-renew via the certbot container."
info "To enable auto-renewal:"
info "  docker compose -f $COMPOSE_FILE --profile certbot up -d certbot"
