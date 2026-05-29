# PASYAKIN SYSTEM — Production Deployment Guide (Docker Compose)

## Architecture

```
Internet
   │
   ▼
┌──────────────────────────────────────────────────────┐
│  Nginx (pasyakin_nginx)                              │
│  Port 80  → ACME challenge + redirect to HTTPS       │
│  Port 443 → SSL termination → proxy to Rails         │
└────────────┬─────────────────────────────────────────┘
             │
             ▼
┌──────────────────────┐     ┌──────────────────────────┐
│  Rails App           │     │  Solid Queue Worker      │
│  (pasyakin_web)      │     │  (pasyakin_queue)        │
│  Port 3000 (int.)    │     │  Background jobs         │
└──────┬───────────────┘     └──────┬───────────────────┘
       │                            │
       ▼                            ▼
┌────────────────────────────────────────────────────────┐
│  PostgreSQL 15 (pasyakin_postgres)                    │
│  + Redis 7 (pasyakin_redis)                          │
└────────────────────────────────────────────────────────┘
```

## Prerequisites

- **Server** with Docker and Docker Compose v2 installed
- **Domain** with DNS A-record pointing to the server IP
- **Ports** 80 and 443 open in firewall
- **Docker Hub** access or private registry for images

## Quick Deploy

```bash
# 1. Clone and enter the project
git clone <repo-url> pasyakin_system
cd pasyakin_system

# 2. Configure environment
cp .env.example .env
# Edit .env:
#   Set RAILS_MASTER_KEY (from config/master.key or Rails credentials)
#   Set SECRET_KEY_BASE (secure random hex string)
#   Set DOMAIN (e.g., pasyakin-system.stepnoy-volk.ru)
#   Set CERTBOT_EMAIL (for Let's Encrypt notifications)
#   Set POSTGRES_PASSWORD (strong password)

# 3. Obtain SSL certificate (first time only)
./init-letsencrypt.sh

# 4. Deploy
./deploy.sh
```

## Step-by-Step Manual Deploy

### 1. Configure Environment

```bash
cp .env.example .env
```

Required variables:

| Variable | Description | Example |
|----------|-------------|---------|
| `RAILS_MASTER_KEY` | Rails credentials decryption key | `abc123...` |
| `SECRET_KEY_BASE` | Session secret (64+ hex chars) | `ed60d9cb...` |
| `DOMAIN` | Your domain name | `pasyakin-system.stepnoy-volk.ru` |
| `CERTBOT_EMAIL` | Email for Let's Encrypt | `admin@example.com` |
| `POSTGRES_PASSWORD` | Database password | `choose-strong-password` |

Generate secrets:

```bash
# Generate SECRET_KEY_BASE
openssl rand -hex 64

# Get RAILS_MASTER_KEY (from local project)
cat config/master.key
```

### 2. SSL Certificate (Let's Encrypt)

```bash
# Automatic: runs nginx, obtains cert, restarts
./init-letsencrypt.sh
```

This will:
1. Start a temporary nginx container for ACME HTTP-01 challenge
2. Request a certificate from Let's Encrypt
3. Place certificates in the `certbot_certs` volume
4. Restart nginx with full SSL configuration

Certificates auto-renew every 12 hours via the certbot container.

### 3. Build and Start

```bash
# Build production images
docker compose -f docker-compose.prod.yml build

# Start all services
docker compose -f docker-compose.prod.yml up -d

# Check health
curl -f https://$DOMAIN/up
```

### 4. Database Migrations

```bash
# Run pending migrations
docker compose -f docker-compose.prod.yml run --rm web bin/rails db:migrate

# Seed data (first time)
docker compose -f docker-compose.prod.yml run --rm web bin/rails db:seed
```

## Test Users

After seeding the database (`bin/rails db:seed`), the following test accounts are available:

### ActiveAdmin (Admin Panel)
| Email | Password | URL |
|-------|----------|-----|
| `admin@pasyakin.system` | `PasyakinAdmin2026!` | `/admin/login` |
| **Доступ**: Управление мастерами, модерация объектов, панель администратора | | |

### Masters Dashboard
| Email | Password | Name | Workshop |
|-------|----------|------|----------|
| `admin@pasyakinsystem.com` | `AdminPass2026!` | System Administrator | PASYAKIN SYSTEM |
| `giovanni@sbilletti.com` | `password123` | Giovanni Sbilletti | Sbilletti Workshop |
| `hiroshi@tanaka.jp` | `password123` | Hiroshi Tanaka | Tanaka Tea Ceremonies |
| `marie@dubois.fr` | `password123` | Marie Dubois | Dubois Antiquities |

Вход: `/masters/login`

### Test Registry Objects (for TRACE verification)
| Index | Object | Status |
|-------|--------|--------|
| `VIA.IT.II.210-0871` | Chapel Bench | APPROVED |
| `VIA.JP.ARTE.002` | Tea Ceremony Set | APPROVED |
| `COLLECTA.FR.003` | Ancient Vessel | APPROVED |
| `VIA.JP.TRACE.004` | Meditation Bell | pending_review |
| `ARTE.IT.005` | Illuminated Manuscript | APPROVED |
| `COLLECTA.GR.006` | Roman Amphora | REJECTED |

> Полный список см. в [docs/CREDENTIALS.md](CREDENTIALS.md) и `db/seeds.rb`.

## Services

| Container | Image | Purpose |
|-----------|-------|---------|
| `pasyakin_nginx` | nginx:1.27-alpine | Reverse proxy, SSL termination |
| `pasyakin_web` | Custom (Dockerfile.prod) | Rails Puma server |
| `pasyakin_queue` | Custom (Dockerfile.prod) | Solid Queue background worker |
| `pasyakin_postgres` | postgres:15-alpine | PostgreSQL database |
| `pasyakin_redis` | redis:7-alpine | Cache (optional, Solid* gems used) |
| `pasyakin_certbot` | certbot/certbot | SSL renewal (profile: certbot) |

## Management Commands

### Logs
```bash
# All services
docker compose -f docker-compose.prod.yml logs -f

# Specific service
docker compose -f docker-compose.prod.yml logs -f web
docker compose -f docker-compose.prod.yml logs -f nginx
```

### Restart
```bash
docker compose -f docker-compose.prod.yml restart
```

### Stop / Start
```bash
docker compose -f docker-compose.prod.yml down
docker compose -f docker-compose.prod.yml up -d
```

### Database Console
```bash
docker compose -f docker-compose.prod.yml exec postgres psql -U pasyakin
```

### Rails Console
```bash
docker compose -f docker-compose.prod.yml run --rm web bin/rails c
```

### Update Application
```bash
# Pull latest code
git pull

# Rebuild and restart
docker compose -f docker-compose.prod.yml build
docker compose -f docker-compose.prod.yml run --rm web bin/rails db:migrate
docker compose -f docker-compose.prod.yml up -d
```

### Manual SSL Renewal
```bash
./scripts/renew-cert.sh
```

## SSL Certificate Renewal

The certbot container runs in the `certbot` profile and renews certificates every 12 hours automatically. To enable it:

```bash
# Start certbot renewal service
docker compose -f docker-compose.prod.yml --profile certbot up -d certbot

# Check renewal logs
docker compose -f docker-compose.prod.yml logs certbot
```

Alternatively, set up a system cron job:

```bash
# Add to crontab (runs daily at 3am)
0 3 * * * cd /path/to/pasyakin_system && docker compose -f docker-compose.prod.yml run --rm certbot renew --webroot-path=/var/www/certbot --quiet && docker compose -f docker-compose.prod.yml exec nginx nginx -s reload
```

## Backup and Restore

### Database Backup
```bash
docker compose -f docker-compose.prod.yml exec -T postgres \
  pg_dump -U pasyakin pasyakin_system_production > backup_$(date +%Y%m%d_%H%M%S).sql
```

### Database Restore
```bash
cat backup.sql | docker compose -f docker-compose.prod.yml exec -T postgres \
  psql -U pasyakin -d pasyakin_system_production
```

### Storage Backup
```bash
# If using local storage (not MinIO/S3)
tar -czf storage_backup_$(date +%Y%m%d).tar.gz storage/
```

## Troubleshooting

| Problem | Check |
|---------|-------|
| SSL cert not valid | Run `./init-letsencrypt.sh` again, verify DNS points to server |
| 502 Bad Gateway | Rails is not running: `docker compose logs web` |
| 503 Service Unavailable | DB is not ready: `docker compose logs postgres` |
| Connection refused | Ports 80/443 not open in firewall |
| Migration errors | Check database connection: `docker compose logs postgres` |

## Monitoring

```bash
# Container resource usage
docker stats

# Disk usage
docker system df

# Nginx access logs
docker compose -f docker-compose.prod.yml logs -f nginx
```
