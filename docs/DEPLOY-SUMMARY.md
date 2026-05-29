# PASYAKIN SYSTEM - Kubernetes Deployment Summary
# ================================================

## ✅ Успешно развернуто на k3s кластере

### 🌐 Доступ к приложению

**URL:** https://pasyakin-system.stepnoy-volk.ru  
**IP:** 88.218.67.149  
**NodePort HTTP:** 30080  
**NodePort HTTPS:** 30443

**Тест:**
```bash
curl -sk -H "Host: pasyakin-system.stepnoy-volk.ru" https://88.218.67.149:30443/up
# Returns: green (healthy)
```

### 📦 Компоненты

| Компонент | Версия | Статус |
|-----------|--------|--------|
| k3s | v1.31.6+k3s1 | ✅ Ready |
| ingress-nginx | latest | ✅ Running |
| cert-manager | v1.20.1 | ✅ Running |
| PostgreSQL | 15-alpine | ✅ Running |
| Redis | 7-alpine | ✅ Running |
| PASYAKIN SYSTEM | latest | ✅ 2/2 pods |

### 🔐 SSL/TLS

- **ClusterIssuer:** letsencrypt-prod (Ready)
- **Certificate:** pasyakin-system-tls (Issuing)
- Автоматическое продление через Let's Encrypt

### 📁 Конфигурация

**Kubeconfig:** `/Users/sv/.kube/config`  
**SSH Key:** `~/.ssh/stepnoy_volk`  
**Namespace:** `pasyakin-system`

### 🗄️ База данных

```
Host: postgres.pasyakin-system.svc.cluster.local
Port: 5432
Database: pasyakin_system_production
User: pasyakin
Password: pasyakin_preview_pwd
```

### 🔴 Redis

```
Host: redis.pasyakin-system.svc.cluster.local
Port: 6379
Password: pasyakin_redis_preview
```

### 🐳 Docker Registry

**Registry:** youdo.cr.cloud.ru  
**Image:** pasyakin-system:latest  
**Architecture:** linux/amd64

### 🔑 SSH доступ

```bash
ssh -i ~/.ssh/stepnoy_volk stepnoy_volk@mail.stepnoy-volk.ru
```

### 📊 Полезные команды

```bash
# Статус всех ресурсов
kubectl get all -n pasyakin-system

# Логи приложения
kubectl logs -n pasyakin-system -l app.kubernetes.io/name=pasyakin-system -f

# Сертификаты
kubectl get certificates -n pasyakin-system
kubectl describe certificate pasyakin-system-tls -n pasyakin-system

# Ingress
kubectl describe ingress pasyakin-system -n pasyakin-system

# Рестарт приложения
kubectl rollout restart deployment pasyakin-system -n pasyakin-system

# Подключение к PostgreSQL
kubectl exec -it -n pasyakin-system postgres-0 -- psql -U pasyakin -d pasyakin_system_production

# Подключение к Redis
kubectl exec -it -n pasyakin-system deploy/redis -- redis-cli -a pasyakin_redis_preview
```

### 🌍 DNS

Для доступа по домену добавьте DNS запись:
```
pasyakin-system.stepnoy-volk.ru.  IN  A  88.218.67.149
```

Или используйте /etc/hosts:
```
88.218.67.149 pasyakin-system.stepnoy-volk.ru
```

### ⚠️ Важно

- PostgreSQL и Redis используют `emptyDir` - данные удаляются при удалении pod
- Для production включите persistent storage
- Пароли следует заменить на более безопасные
- Certificate выпускается автоматически (может занять 5-10 минут)

### 📝 Файлы

| Файл | Описание |
|------|----------|
| `/Users/sv/.kube/config` | Kubeconfig для доступа к кластеру |
| `~/.ssh/stepnoy_volk` | SSH ключ для доступа к серверу |
| `k8s-infra.yaml` | Манифесты инфраструктуры |
| `k8s-cert-issuer.yaml` | ClusterIssuer для Let's Encrypt |
| `helm/pasyakin-system/` | Helm chart приложения |

---

**Deployed:** 2026-03-31  
**Server:** mail.stepnoy-volk.ru (Ubuntu 24.04.4 LTS)  
**k3s:** v1.31.6+k3s1
