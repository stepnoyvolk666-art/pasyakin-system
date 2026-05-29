# PASYAKIN SYSTEM - Deployment to youdo.cr.cloud.ru
# ===================================================

## ✅ Образ загружен в registry

**Image:** `youdo.cr.cloud.ru/pasyakin-system:latest`  
**Tags:** `latest`, `v1.0.0`

## 🚀 Быстрый деплой

```bash
cd /Users/sv/youdo/pasyakin/pasyakin_system

# 1. Подключить SSH туннель
ssh -f -N -o StrictHostKeyChecking=accept-new -L 6443:localhost:6443 stepnoy_volk@mail.stepnoy-volk.ru

# 2. Запустить деплой
./deploy-youdo.sh
```

## 📋 Ручной деплой

### 1. Создать namespace и secret

```bash
kubectl create namespace pasyakin-system

kubectl create secret docker-registry youdo-registry-secret \
  --docker-server=youdo.cr.cloud.ru \
  --docker-username="63fb4e19a792b48a8e845fde37109b8a" \
  --docker-password="139420a7c72a0316215082173155798c" \
  --namespace=pasyakin-system
```

### 2. Deploy инфраструктура

```bash
kubectl apply -f k8s-infra.yaml
```

### 3. Deploy приложение

```bash
helm upgrade --install pasyakin-system ./helm/pasyakin-system \
  --namespace pasyakin-system \
  --set image.repository=youdo.cr.cloud.ru/pasyakin-system \
  --set image.tag=latest \
  --set imagePullSecrets[0].name=youdo-registry-secret \
  --set secrets.secretKeyBase=$(openssl rand -hex 64) \
  --wait --timeout 10m
```

### 4. Миграции

```bash
kubectl run db-migrate --rm -it --namespace pasyakin-system \
  --image=youdo.cr.cloud.ru/pasyakin-system:latest \
  --env="RAILS_ENV=production" \
  --env="DATABASE_URL=postgresql://pasyakin:pasyakin_preview_pwd@postgres:5432/pasyakin_system_production" \
  -- bin/rails db:prepare
```

## 🔍 Проверка

```bash
# Статус
kubectl get all -n pasyakin-system

# Логи
kubectl logs -n pasyakin-system -l app.kubernetes.io/name=pasyakin-system -f

# Ingress
kubectl describe ingress pasyakin-system -n pasyakin-system
```

## 📁 Файлы

| Файл | Описание |
|------|----------|
| `deploy-youdo.sh` | Скрипт автоматического деплоя |
| `k8s-infra.yaml` | Манифесты инфраструктуры (PostgreSQL + Redis) |
| `helm/pasyakin-system/` | Helm chart |
| `Dockerfile.prod` | Production Dockerfile |

## 🔐 Credentials

**Registry:** `youdo.cr.cloud.ru`  
**Username:** `63fb4e19a792b48a8e845fde37109b8a`  
**Password:** `139420a7c72a0316215082173155798c`

**Database:**
- User: `pasyakin`
- Password: `pasyakin_preview_pwd`
- Database: `pasyakin_system_production`

**Redis:**
- Password: `pasyakin_redis_preview`

## ⚠️ Важно

- SSH туннель должен быть активен: `ssh -f -N -L 6443:localhost:6443 stepnoy_volk@mail.stepnoy-volk.ru`
- Для production замените пароли на безопасные
- PostgreSQL и Redis используют `emptyDir` (данные удаляются при перезапуске)

## 🗑️ Uninstall

```bash
helm uninstall pasyakin-system -n pasyakin-system
kubectl delete namespace pasyakin-system
```
