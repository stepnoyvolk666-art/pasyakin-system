# PASYAKIN SYSTEM - Kubernetes Deployment
# ========================================

## ✅ Helm Chart готов к деплою

### Расположение
```
/Users/sv/youdo/pasyakin/pasyakin_system/
├── helm/pasyakin-system/     # Helm chart
├── deploy-k8s.sh             # Скрипт деплоя
├── Dockerfile.prod           # Production Dockerfile
└── helm/DEPLOY.md            # Полная документация
```

## 🎯 Конфигурация

| Параметр | Значение |
|----------|----------|
| Domain | preview.stepnoy-volk.ru |
| Namespace | pasyakin-system |
| Replicas | 2 |
| PostgreSQL | 10Gi |
| Redis | 2Gi |

## 🚀 Деплой

### Автоматический (рекомендуется)

```bash
cd /Users/sv/youdo/pasyakin/pasyakin_system

# Подключить VPN/доступ к кластеру
./deploy-k8s.sh
```

### Ручной

```bash
# 1. Namespace
kubectl create namespace pasyakin-system

# 2. PostgreSQL
helm repo add bitnami https://charts.bitnami.com/bitnami
helm upgrade --install pasyakin-system-postgresql \
  oci://registry-1.docker.io/bitnamicharts/postgresql \
  --namespace pasyakin-system \
  --set auth.password="secure_pwd" \
  --wait

# 3. Redis
helm upgrade --install pasyakin-system-redis \
  oci://registry-1.docker.io/bitnamicharts/redis \
  --namespace pasyakin-system \
  --wait

# 4. Docker image
docker build -f Dockerfile.prod \
  --build-arg RAILS_MASTER_KEY=$(openssl rand -hex 32) \
  --build-arg SECRET_KEY_BASE=$(openssl rand -hex 64) \
  -t ghcr.io/pasyakin/pasyakin-system:latest .
docker push ghcr.io/pasyakin/pasyakin-system:latest

# 5. Application
helm upgrade --install pasyakin-system \
  ./helm/pasyakin-system \
  --namespace pasyakin-system \
  --set image.tag=latest \
  --wait
```

## ⚠️ Важно

**Кластер Kubernetes (88.218.67.149:6443) требует доступа из определенной сети!**

Для деплоя необходимо:
1. Подключить VPN к сети кластера
2. Или добавить ваш IP в whitelist
3. Или выполнять деплой из сети с доступом

## 📊 Проверка после деплоя

```bash
# Статус
kubectl get all -n pasyakin-system

# Логи
kubectl logs -n pasyakin-system -l app.kubernetes.io/name=pasyakin-system -f

# Ingress
kubectl describe ingress pasyakin-system -n pasyakin-system

# Тест
curl -I https://preview.stepnoy-volk.ru/up
```

## 🔧 Troubleshooting

```bash
# Restart
kubectl rollout restart deployment/pasyakin-system -n pasyakin-system

# Rollback
helm rollback pasyakin-system -n pasyakin-system

# Uninstall
helm uninstall pasyakin-system -n pasyakin-system
helm uninstall pasyakin-system-postgresql -n pasyakin-system
helm uninstall pasyakin-system-redis -n pasyakin-system
```

## 📞 

При проблемах с доступом к кластеру обратитесь к администратору Kubernetes.
