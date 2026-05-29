# PASYAKIN SYSTEM

**Strategic Advisory · Compliance · Registry Infrastructure**

Premium presentation website for PASYAKIN SYSTEM brand with registry infrastructure and TRACE verification system.

## 🚀 Features

- **Homepage** - Premium landing page with brand presentation
- **Registry** - Catalog of certified objects with detailed information
- **TRACE Verification** - Certificate verification system using unique registry indices
- **Master Dashboard** - Secure portal for certified masters to manage objects
- **Responsive Design** - Mobile-first approach with breakpoints at 768px, 1024px, 1440px
- **Docker Deployment** - Multi-stage Docker build for production

## 🛠 Tech Stack

- **Backend**: Ruby on Rails 8.1
- **Frontend**: HTML5, CSS3, JavaScript (Vanilla)
- **Database**: PostgreSQL 15
- **Cache**: Redis 7
- **Authentication**: Devise (custom implementation for Masters)
- **Containerization**: Docker, Docker Compose

## 📋 Requirements

- Ruby 3.3.5
- PostgreSQL 15
- Redis 7
- Docker & Docker Compose (for containerized deployment)
- Node.js 18+ (for asset compilation)

## 🚀 Quick Start

### Local Development

1. **Clone the repository**
```bash
cd pasyakin_system
```

2. **Install dependencies**
```bash
bundle install
```

3. **Start Docker services (PostgreSQL + Redis)**
```bash
docker compose up -d
```

4. **Setup database**
```bash
bin/rails db:create db:migrate
```

5. **Start development server**
```bash
bin/dev
```

6. **Open browser**
```
http://localhost:3000
```

### Production Deployment (Docker Compose with SSL)

```bash
# 1. Configure environment
cp .env.example .env
# Edit .env: set DOMAIN, CERTBOT_EMAIL, RAILS_MASTER_KEY, POSTGRES_PASSWORD

# 2. Obtain SSL certificate (first time only)
./init-letsencrypt.sh

# 3. Deploy
./deploy.sh
```

See [docs/DEPLOY-PRODUCTION.md](docs/DEPLOY-PRODUCTION.md) for complete production deployment guide.

## 📁 Project Structure

```
pasyakin_system/
├── app/                                 # Rails application
├── config/                              # Configuration files
├── db/                                  # Database schema and migrations
├── docs/                                # 📄 Documentation (all docs here)
│   ├── CMS-DOCS.md                      # CMS management guide
│   ├── COMPLIANCE-REPORT.md             # Compliance report (RU)
│   ├── CREDENTIALS.md                   # Credentials reference
│   ├── DEPLOY-PRODUCTION.md             # Production deployment guide
│   ├── DEPLOY-SUMMARY.md                # K8s deployment summary (RU)
│   ├── DEPLOY-YOUDO.md                  # Youdo registry deployment (RU)
│   ├── GITLAB-CI-SETUP.md               # GitLab CI setup guide
│   ├── K8S-README.md                    # K8s deployment guide
│   ├── QWEN.md                          # AI memory management note
│   └── TRACE-PDF-DOCS.md                # PDF certificate API docs
├── helm/                                # Helm chart for K8s
├── nginx/                               # Nginx configuration
│   ├── nginx.conf                       # Main nginx config
│   └── conf.d/pasyakin.conf             # Site config with SSL
├── scripts/                             # Utility scripts
├── docker-compose.yml                   # Development (PostgreSQL + Redis)
├── docker-compose.prod.yml              # Production (full stack + SSL)
├── Dockerfile                           # Multi-stage Docker build
├── Dockerfile.prod                      # Production-optimized Docker
├── deploy.sh                            # Production deployment script
├── init-letsencrypt.sh                  # SSL certificate bootstrap
└── .env.example                         # Environment template
```

## 🔐 Security

- Password encryption using bcrypt
- CSRF protection enabled
- Secure session management
- Environment variables for sensitive data
- Non-root user in production Docker container

## 📊 Database Schema

### Masters
- email (unique)
- encrypted_password
- name
- company
- reset_password_token
- remember_created_at

### Registry Objects
- name
- registry_index (unique)
- master_id (foreign key)
- origin
- material
- year
- series
- photo (URL)

### Traces
- registry_index
- registry_object_id (foreign key)
- status (APPROVED/PENDING/REJECTED)
- verified_at

## 🌐 Routes

| Path | Controller#Action | Description |
|------|------------------|-------------|
| `/` | home#index | Homepage |
| `/about` | home#about | About page |
| `/contact` | home#contact | Contact page |
| `/registry` | registry#index | Registry listing |
| `/registry/:slug` | registry#show | Object details |
| `/trace` | trace#show | TRACE verification |
| `/trace/:index` | trace#verify | Verify specific index |
| `/masters/login` | masters/sessions#new | Master login |
| `/masters/dashboard` | masters/dashboard#index | Master dashboard |
| `/api/trace` | api/trace#show | TRACE API endpoint |

## 🎨 Design System

### Colors
- Primary: `#000000` (Black)
- Secondary: `#474646` (Dark Gray)
- Background: `#ffffff` (White)
- Surface: `#f5f5f5` (Light Gray)
- Border: `#e0e0e0` (Gray)

### Typography
- Font: LUXERIE (primary), Helvetica Neue (fallback)
- Base size: 16px
- Headings: 400 weight, 0.05em letter-spacing

### Breakpoints
- Mobile: 375px
- Tablet: 768px
- Desktop: 1024px
- Large: 1440px

## 🔧 Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `RAILS_ENV` | Rails environment | `production` |
| `RAILS_MASTER_KEY` | Rails credentials key | Required |
| `SECRET_KEY_BASE` | Session secret | Auto-generated |
| `DATABASE_URL` | PostgreSQL connection | Required |
| `REDIS_URL` | Redis connection | `redis://localhost:6379/0` |
| `POSTGRES_PASSWORD` | Database password | - |
| `POSTGRES_PORT` | Database port | `5433` |
| `REDIS_PORT` | Redis port | `6380` |
| `WEB_PORT` | Web server port | `3000` |

## 📝 API Endpoints

### TRACE Verification

**GET /api/trace?index={registry_index}**

Response (Found):
```json
{
  "status": "APPROVED",
  "object": "Chapel Bench",
  "master": "Giovanni Sbilletti",
  "registry": "COLLECTA",
  "date": "19 April 2024"
}
```

Response (Not Found):
```json
{
  "status": "NOT_FOUND",
  "message": "Запись не найдена. Предоставленный индекс не зарегистрирован."
}
```

## 🧪 Testing

```bash
# Run tests
bin/rails test

# Run Rubocop
bin/rubocop

# Run Brakeman security scan
bin/brakeman
```

## 📄 License

© 2026 PASYAKIN SYSTEM. All rights reserved.

## 👤 Contact

**Sergey Pasyakin**  
Strategic Advisor · Compliance & Risk  
Email: contact@pasyakinsystem.com  
Location: Moscow, Russia
