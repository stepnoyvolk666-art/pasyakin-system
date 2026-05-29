#!/bin/bash
# PASYAKIN SYSTEM - Manual SSL Certificate Renewal
# =================================================
# Use this for manual renewal if the automatic renewal fails.
#
# Usage: ./scripts/renew-cert.sh

set -e

echo "Renewing Let's Encrypt certificates..."
docker compose -f docker-compose.prod.yml run --rm certbot renew --webroot-path=/var/www/certbot
docker compose -f docker-compose.prod.yml exec nginx nginx -s reload

echo "Certificate renewal completed."
