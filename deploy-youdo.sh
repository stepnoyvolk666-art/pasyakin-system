#!/bin/bash
# PASYAKIN SYSTEM - Deploy to Kubernetes with youdo.cr.cloud.ru registry
# =========================================================================

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }
log_step() { echo -e "${BLUE}[STEP]${NC} $1"; }

# Configuration
NAMESPACE="${NAMESPACE:-pasyakin-system}"
DOMAIN="preview.stepnoy-volk.ru"
IMAGE_REPO="youdo.cr.cloud.ru/pasyakin-system"
IMAGE_TAG="${IMAGE_TAG:-latest}"

# Docker registry credentials
DOCKER_USER="63fb4e19a792b48a8e845fde37109b8a"
DOCKER_PASS="139420a7c72a0316215082173155798c"
DOCKER_SERVER="youdo.cr.cloud.ru"

# Check prerequisites
for cmd in kubectl helm docker; do
    command -v $cmd >/dev/null 2>&1 || { log_error "$cmd required"; exit 1; }
done

# Set kubeconfig
export KUBECONFIG="${KUBECONFIG:-/Users/sv/.kube/config}"

log_step "Checking Kubernetes cluster connection..."
if ! kubectl cluster-info >/dev/null 2>&1; then
    log_error "Cannot connect to Kubernetes cluster"
    log_error "Check SSH tunnel: ssh -f -N -L 6443:localhost:6443 stepnoy_volk@mail.stepnoy-volk.ru"
    exit 1
fi

log_info "Connected to: $(kubectl config current-context)"

# Create namespace
log_step "Creating namespace ${NAMESPACE}..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

# Create registry secret
log_step "Creating Docker registry secret..."
kubectl create secret docker-registry youdo-registry-secret \
    --docker-server=${DOCKER_SERVER} \
    --docker-username="${DOCKER_USER}" \
    --docker-password="${DOCKER_PASS}" \
    --namespace=${NAMESPACE} \
    --dry-run=client -o yaml | kubectl apply -f -

# Deploy infrastructure (PostgreSQL + Redis)
log_step "Deploying infrastructure (PostgreSQL + Redis)..."
kubectl apply -f k8s-infra.yaml

log_info "Waiting for PostgreSQL to be ready..."
kubectl wait --for=condition=Ready pod/postgres-0 -n ${NAMESPACE} --timeout=300s

log_info "Waiting for Redis to be ready..."
kubectl wait --for=condition=Ready pod -l app=redis -n ${NAMESPACE} --timeout=120s

# Generate secrets
if [ -z "$RAILS_MASTER_KEY" ]; then
    export RAILS_MASTER_KEY=$(openssl rand -hex 32)
    log_warn "Generated RAILS_MASTER_KEY - save it securely!"
fi

if [ -z "$SECRET_KEY_BASE" ]; then
    export SECRET_KEY_BASE=$(openssl rand -hex 64)
fi

# Deploy application
log_step "Deploying PASYAKIN SYSTEM..."
helm upgrade --install pasyakin-system ./helm/pasyakin-system \
    --namespace ${NAMESPACE} \
    --set image.repository=${IMAGE_REPO} \
    --set image.tag=${IMAGE_TAG} \
    --set image.pullPolicy=Always \
    --set secrets.secretKeyBase=${SECRET_KEY_BASE} \
    --set ingress.hosts[0].host=${DOMAIN} \
    --set ingress.tls[0].hosts[0]=${DOMAIN} \
    --set imagePullSecrets[0].name=youdo-registry-secret \
    --wait --timeout 10m

# Wait for rollout
log_step "Waiting for deployment rollout..."
kubectl rollout status deployment/pasyakin-system -n ${NAMESPACE} --timeout=300s

# Run migrations
log_step "Running database migrations..."
kubectl run db-migrate --rm -it --namespace ${NAMESPACE} \
    --image=${IMAGE_REPO}:${IMAGE_TAG} \
    --env="RAILS_ENV=production" \
    --env="SECRET_KEY_BASE=${SECRET_KEY_BASE}" \
    --env="RAILS_MASTER_KEY=${RAILS_MASTER_KEY}" \
    --env="DATABASE_URL=postgresql://pasyakin:pasyakin_preview_pwd@postgres:5432/pasyakin_system_production" \
    --env="REDIS_URL=redis://:pasyakin_redis_preview@redis:6379/0" \
    --restart=Never \
    -- bin/rails db:prepare 2>&1 || log_warn "Migration may have already run"

# Get info
echo ""
log_info "✅ Deployment complete!"
echo ""
echo "📊 Application: https://${DOMAIN}"
echo "📁 Namespace: ${NAMESPACE}"
echo "🏷️  Image: ${IMAGE_REPO}:${IMAGE_TAG}"
echo ""
echo "Useful commands:"
echo "  kubectl get all -n ${NAMESPACE}"
echo "  kubectl logs -n ${NAMESPACE} -l app.kubernetes.io/name=pasyakin-system -f"
echo "  kubectl describe ingress pasyakin-system -n ${NAMESPACE}"
echo ""
