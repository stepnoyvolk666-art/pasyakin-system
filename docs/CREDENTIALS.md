# PASYAKIN SYSTEM — Credentials

> ⚠️ **Внимание:** Этот файл содержит чувствительные данные. Не коммитьте в публичный репозиторий.

---

## 🔐 Master Accounts

### Administrator
| Поле | Значение |
|------|----------|
| **URL** | https://pasyakin-system.stepnoy-volk.ru/masters/login |
| **Email** | `admin@pasyakinsystem.com` |
| **Password** | `AdminPass2026!` |
| **Role** | `admin` |
| **Доступ** | Admin Dashboard (`/admin/dashboard`) — управление мастерами, модерация объектов |

### Masters
| # | Email | Password | Company |
|---|-------|----------|---------|
| 1 | `giovanni@sbilletti.com` | `password123` | Sbilletti Workshop |
| 2 | `hiroshi@tanaka.jp` | `password123` | Tanaka Tea Ceremonies |
| 3 | `marie@dubois.fr` | `password123` | Dubois Antiquities |

---

## 🛡️ ActiveAdmin (Internal)

| Поле | Значение |
|------|----------|
| **URL** | https://pasyakin-system.stepnoy-volk.ru/admin/login |
| **Email** | `admin@pasyakin.system` |
| **Password** | `PasyakinAdmin2026!` |

---

## 🗄️ Database (PostgreSQL)

| Поле | Значение |
|------|----------|
| **Host** | `postgres.pasyakin-system.svc.cluster.local` |
| **Port** | `5432` |
| **Database** | `pasyakin_system_production` |
| **User** | `pasyakin` |
| **Password** | `pasyakin_preview_pwd` |

---

## 🔴 Redis

| Поле | Значение |
|------|----------|
| **Host** | `redis.pasyakin-system.svc.cluster.local` |
| **Port** | `6379` |
| **Password** | `pasyakin_redis_preview` |

---

## 🐳 Docker Registry

| Поле | Значение |
|------|----------|
| **Registry** | `youdo.cr.cloud.ru` |
| **Username** | `63fb4e19a792b48a8e845fde37109b8a` |
| **Password** | `139420a7c72a0316215082173155798c` |
| **Image** | `youdo.cr.cloud.ru/pasyakin-system` |

---

## 🖥️ Server Access

| Поле | Значение |
|------|----------|
| **Host** | `mail.stepnoy-volk.ru` |
| **IP** | `88.218.67.149` |
| **User** | `stepnoy_volk` |
| **SSH Key** | `~/.ssh/stepnoy_volk` |

---

## 🌐 URLs

| Service | URL |
|---------|-----|
| **Homepage** | https://pasyakin-system.stepnoy-volk.ru |
| **Registry** | https://pasyakin-system.stepnoy-volk.ru/registry |
| **TRACE** | https://pasyakin-system.stepnoy-volk.ru/trace |
| **Masters Login** | https://pasyakin-system.stepnoy-volk.ru/masters/login |
| **Admin Dashboard** | https://pasyakin-system.stepnoy-volk.ru/admin/dashboard |
| **ActiveAdmin** | https://pasyakin-system.stepnoy-volk.ru/admin/login |
| **Health Check** | https://pasyakin-system.stepnoy-volk.ru/up |

---

## 📋 Versioning

Формат версий: `YYYYMMDD-N`

| Version | Date | Description |
|---------|------|-------------|
| `20260408-1` | 2026-04-08 | Admin Dashboard, moderation system |
| `20260408-2` | 2026-04-08 | Fix routes, Active Storage mount |

---

*Last updated: 2026-04-08*
