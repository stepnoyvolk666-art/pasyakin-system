# PASYAKIN SYSTEM - Kubernetes Helm Chart
# ========================================

## 📦 Chart Structure

```
helm/pasyakin-system/
├── Chart.yaml                 # Chart metadata
├── values.yaml                # Configuration values
├── templates/
│   ├── _helpers.tpl          # Template helpers
│   ├── deployment.yaml        # Application deployment
│   ├── service.yaml           # Kubernetes Service
│   ├── ingress.yaml           # Ingress (preview.stepnoy-volk.ru)
│   └── secrets.yaml           # Kubernetes Secrets
```

## 🚀 Deployment Instructions

### Prerequisites

1. Access to Kubernetes cluster
2. `kubectl` configured with cluster credentials
3. `helm` v3.x installed
4. `docker` for building images

### Quick Deploy

```bash
cd /Users/sv/youdo/pasyakin/pasyakin_system

# Set environment variables (optional - auto-generated if not set)
export RAILS_MASTER_KEY="your-master-key"
export SECRET_KEY_BASE="your-secret-key"

# Run deployment script
./deploy-k8s.sh
```

### Manual Deploy

#### 1. Create namespace

```bash
kubectl create namespace pasyakin-system
```

#### 2. Deploy PostgreSQL

```bash
helm repo add bitnami https://charts.bitnami.com/bitnami
helm repo update

helm upgrade --install pasyakin-system-postgresql \
  oci://registry-1.docker.io/bitnamicharts/postgresql \
  --namespace pasyakin-system \
  --set auth.postgresPassword="secure_password_here" \
  --set auth.username="pasyakin" \
  --set auth.password="secure_password_here" \
  --set auth.database="pasyakin_system_production" \
  --set primary.persistence.size=10Gi \
  --wait --timeout 10m
```

#### 3. Deploy Redis

```bash
helm upgrade --install pasyakin-system-redis \
  oci://registry-1.docker.io/bitnamicharts/redis \
  --namespace pasyakin-system \
  --set auth.password="secure_redis_password" \
  --set master.persistence.size=2Gi \
  --wait --timeout 5m
```

#### 4. Build and push Docker image

```bash
docker build -f Dockerfile.prod \
  --build-arg RAILS_MASTER_KEY=$(openssl rand -hex 32) \
  --build-arg SECRET_KEY_BASE=$(openssl rand -hex 64) \
  -t ghcr.io/pasyakin/pasyakin-system:latest \
  .

docker push ghcr.io/pasyakin/pasyakin-system:latest
```

#### 5. Deploy application

```bash
helm upgrade --install pasyakin-system \
  ./helm/pasyakin-system \
  --namespace pasyakin-system \
  --set image.repository=ghcr.io/pasyakin/pasyakin-system \
  --set image.tag=latest \
  --set secrets.secretKeyBase=$(openssl rand -hex 64) \
  --set ingress.hosts[0].host=preview.stepnoy-volk.ru \
  --wait --timeout 10m
```

#### 6. Run migrations

```bash
kubectl run db-migrate --rm -it --namespace pasyakin-system \
  --image=ghcr.io/pasyakin/pasyakin-system:latest \
  --env="RAILS_ENV=production" \
  --env="SECRET_KEY_BASE=your-secret-key" \
  --env="RAILS_MASTER_KEY=your-master-key" \
  -- bin/rails db:prepare
```

## 📊 Verification

### Check deployment

```bash
kubectl get all -n pasyakin-system
```

### View logs

```bash
kubectl logs -n pasyakin-system -l app.kubernetes.io/name=pasyakin-system -f
```

### Check ingress

```bash
kubectl get ingress -n pasyakin-system
kubectl describe ingress pasyakin-system -n pasyakin-system
```

### Test application

```bash
curl -I https://preview.stepnoy-volk.ru/up
```

## 🔧 Troubleshooting

### Pod not starting

```bash
kubectl describe pod -n pasyakin-system -l app.kubernetes.io/name=pasyakin-system
```

### Database connection issues

```bash
kubectl exec -it -n pasyakin-system deployment/pasyakin-system -- \
  bin/rails db:migrate:status
```

### Restart deployment

```bash
kubectl rollout restart deployment/pasyakin-system -n pasyakin-system
```

### Rollback release

```bash
helm rollback pasyakin-system -n pasyakin-system
```

## 🗑️ Uninstall

```bash
helm uninstall pasyakin-system -n pasyakin-system
helm uninstall pasyakin-system-redis -n pasyakin-system
helm uninstall pasyakin-system-postgresql -n pasyakin-system
kubectl delete namespace pasyakin-system
```

## 📝 Configuration

### Values

| Parameter | Description | Default |
|-----------|-------------|---------|
| `replicaCount` | Number of pod replicas | 2 |
| `image.repository` | Docker image repository | ghcr.io/pasyakin/pasyakin-system |
| `image.tag` | Docker image tag | latest |
| `service.port` | Service port | 80 |
| `service.targetPort` | Container port | 3000 |
| `ingress.hosts[0].host` | Domain name | preview.stepnoy-volk.ru |
| `resources.limits.cpu` | CPU limit | 500m |
| `resources.limits.memory` | Memory limit | 512Mi |
| `postgresql.auth.password` | Database password | Auto-generated |
| `redis.auth.password` | Redis password | Auto-generated |

## 🔐 Security

- Secrets stored in Kubernetes Secrets
- Non-root container user
- Read-only root filesystem
- Network policies recommended
- TLS enabled for ingress

## 📞 Support

Email: contact@pasyakinsystem.com
