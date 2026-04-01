#!/bin/bash
# PASYAKIN SYSTEM - Kubernetes Deployment Script
# ===============================================
# Deploys to: preview.stepnoy-volk.ru
# Namespace: pasyakin-system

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
CHART_PATH="./helm/pasyakin-system"
RELEASE_NAME="pasyakin-system"
NAMESPACE="${NAMESPACE:-pasyakin-system}"
DOMAIN="preview.stepnoy-volk.ru"

# Use Docker Hub or local registry
IMAGE_REPO="${IMAGE_REPO:-pasyakin/pasyakin-system}"
IMAGE_TAG="${IMAGE_TAG:-$(git rev-parse --short HEAD 2>/dev/null || echo 'latest')}"

# Check prerequisites
for cmd in kubectl helm docker; do
    command -v $cmd >/dev/null 2>&1 || { log_error "$cmd required"; exit 1; }
done

# Set kubeconfig
export KUBECONFIG="${KUBECONFIG:-/Users/sv/.kube/config}"

log_step "Checking Kubernetes cluster connection..."
if ! kubectl cluster-info >/dev/null 2>&1; then
    log_error "Cannot connect to Kubernetes cluster"
    log_error "Check your kubeconfig at $KUBECONFIG"
    exit 1
fi

log_info "Connected to: $(kubectl config current-context)"
log_info "Server: $(kubectl config view --minify -o jsonpath='{.clusters[0].cluster.server}')"

# Test cluster access
if ! kubectl get namespace kube-system >/dev/null 2>&1; then
    log_error "Cannot access cluster - check network/VPN"
    exit 1
fi

# Create namespace
log_step "Creating namespace ${NAMESPACE}..."
kubectl create namespace ${NAMESPACE} --dry-run=client -o yaml | kubectl apply -f -

# Generate secrets
if [ -z "$RAILS_MASTER_KEY" ]; then
    export RAILS_MASTER_KEY=$(openssl rand -hex 32)
    log_warn "Generated RAILS_MASTER_KEY - save it securely!"
    echo "RAILS_MASTER_KEY: ${RAILS_MASTER_KEY}"
fi

if [ -z "$SECRET_KEY_BASE" ]; then
    export SECRET_KEY_BASE=$(openssl rand -hex 64)
fi

# Build Docker image
log_step "Building Docker image: ${IMAGE_REPO}:${IMAGE_TAG}..."
docker build -f Dockerfile.prod \
    --build-arg RAILS_MASTER_KEY=${RAILS_MASTER_KEY} \
    --build-arg SECRET_KEY_BASE=${SECRET_KEY_BASE} \
    -t ${IMAGE_REPO}:${IMAGE_TAG} \
    -t ${IMAGE_REPO}:latest \
    .

# Save image to tar for k3s import
log_step "Saving Docker image for k3s import..."
docker save -o /tmp/pasyakin-system-${IMAGE_TAG}.tar ${IMAGE_REPO}:${IMAGE_TAG}

# Load image into k3s cluster
log_step "Loading Docker image into k3s cluster..."
kubectl get nodes -o name | while read node; do
    NODE_NAME=$(echo $node | cut -d'/' -f2)
    if [[ $NODE_NAME == *"docker"* ]] || [[ $NODE_NAME == *"k3s"* ]]; then
        docker cp /tmp/pasyakin-system-${IMAGE_TAG}.tar ${NODE_NAME}:/tmp/
        docker exec ${NODE_NAME} ctr -n k8s.io images import /tmp/pasyakin-system-${IMAGE_TAG}.tar
        docker exec ${NODE_NAME} rm -f /tmp/pasyakin-system-${IMAGE_TAG}.tar
    fi
done 2>/dev/null || log_warn "Could not load image directly to cluster - will try to pull"

# Push to registry (optional - for multi-node clusters)
log_step "Pushing Docker image to registry..."
if docker push ${IMAGE_REPO}:${IMAGE_TAG} 2>/dev/null; then
    docker push ${IMAGE_REPO}:latest 2>/dev/null || true
    log_info "Image pushed: ${IMAGE_REPO}:${IMAGE_TAG}"
else
    log_warn "Could not push to registry - using local image"
fi

# Add Helm repos
log_step "Configuring Helm repositories..."
helm repo add bitnami https://charts.bitnami.com/bitnami 2>/dev/null || true
helm repo update

# Deploy PostgreSQL
log_step "Deploying PostgreSQL..."
helm upgrade --install ${RELEASE_NAME}-postgresql \
    oci://registry-1.docker.io/bitnamicharts/postgresql \
    --namespace ${NAMESPACE} \
    --set auth.postgresPassword="pasyakin_$(openssl rand -hex 8)" \
    --set auth.username="pasyakin" \
    --set auth.password="pasyakin_$(openssl rand -hex 8)" \
    --set auth.database="pasyakin_system_production" \
    --set primary.persistence.size=10Gi \
    --set primary.resources.limits.cpu=500m \
    --set primary.resources.limits.memory=512Mi \
    --wait --timeout 10m
log_info "PostgreSQL deployed"

# Deploy Redis
log_step "Deploying Redis..."
helm upgrade --install ${RELEASE_NAME}-redis \
    oci://registry-1.docker.io/bitnamicharts/redis \
    --namespace ${NAMESPACE} \
    --set auth.password="pasyakin_$(openssl rand -hex 8)" \
    --set master.persistence.size=2Gi \
    --set master.resources.limits.cpu=250m \
    --set master.resources.limits.memory=256Mi \
    --wait --timeout 5m
log_info "Redis deployed"

# Deploy application
log_step "Deploying PASYAKIN SYSTEM..."
helm upgrade --install ${RELEASE_NAME} ${CHART_PATH} \
    --namespace ${NAMESPACE} \
    --set image.tag=${IMAGE_TAG} \
    --set image.repository=${IMAGE_REPO} \
    --set secrets.secretKeyBase=${SECRET_KEY_BASE} \
    --set ingress.hosts[0].host=${DOMAIN} \
    --set ingress.tls[0].hosts[0]=${DOMAIN} \
    --wait --timeout 10m

# Wait for rollout
log_step "Waiting for deployment rollout..."
kubectl rollout status deployment/${RELEASE_NAME} -n ${NAMESPACE} --timeout=300s

# Get ingress IP
INGRESS_IP=$(kubectl get ingress ${RELEASE_NAME} -n ${NAMESPACE} -o jsonpath='{.status.loadBalancer.ingress[0].ip}' 2>/dev/null || echo "pending")

echo ""
log_info "✅ Deployment complete!"
echo ""
echo "📊 Application URL: https://${DOMAIN}"
echo "📁 Namespace: ${NAMESPACE}"
echo "🔗 Ingress IP: ${INGRESS_IP}"
echo "🏷️  Image Tag: ${IMAGE_TAG}"
echo ""
echo "Useful commands:"
echo "  kubectl get all -n ${NAMESPACE}"
echo "  kubectl logs -n ${NAMESPACE} -l app.kubernetes.io/name=${RELEASE_NAME} -f"
echo "  kubectl describe ingress ${RELEASE_NAME} -n ${NAMESPACE}"
echo "  kubectl rollout restart deployment/${RELEASE_NAME} -n ${NAMESPACE}"
echo ""
