#!/bin/bash

# Unified Helm Deployment Script
# Usage: ./deploy.sh dev|qa

set -e  # Exit on error

ENV=${1:-dev}

# Validation
if [[ "$ENV" != "dev" && "$ENV" != "qa" ]]; then
    echo "❌ Error: Environment must be 'dev' or 'qa'"
    echo "Usage: $0 [dev|qa]"
    exit 1
fi

NAMESPACE=$ENV
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VALUES_FILE="$SCRIPT_DIR/values/$ENV/values.yaml"
CHARTS_DIR="$SCRIPT_DIR/charts"

# Check if values file exists
if [[ ! -f "$VALUES_FILE" ]]; then
    echo "❌ Error: Values file not found: $VALUES_FILE"
    exit 1
fi

echo ""
echo "╔════════════════════════════════════════════════════════════╗"
echo "║         Helm Deployment - $ENV Environment                ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "📦 Environment: $ENV"
echo "📁 Namespace: $NAMESPACE"
echo "⚙️  Values File: $VALUES_FILE"
echo ""

# Create namespace
echo "Creating namespace '$NAMESPACE'..."
kubectl create namespace $NAMESPACE --dry-run=client -o yaml | kubectl apply -f -
echo "✓ Namespace '$NAMESPACE' ready"
echo ""

# Deploy MySQL
echo "1️⃣  Deploying MySQL..."
helm upgrade --install mysql-$ENV $CHARTS_DIR/mysql \
    -f $VALUES_FILE \
    -n $NAMESPACE \
    --set mysql.database="$(grep 'database:' $VALUES_FILE | awk '{print $2}')" \
    --set mysql.user="$(grep 'user:' $VALUES_FILE | head -1 | awk '{print $2}')" \
    --set mysql.rootPassword="$(grep 'rootPassword:' $VALUES_FILE | awk '{print $2}')" \
    --set mysql.dbPassword="$(grep 'dbPassword:' $VALUES_FILE | awk '{print $2}')" \
    > /dev/null 2>&1
echo "✓ MySQL deployed"
echo "   Waiting for MySQL to start..."
sleep 15
echo ""

# Deploy Kafka
echo "2️⃣  Deploying Kafka..."
helm upgrade --install kafka-$ENV $CHARTS_DIR/kafka \
    -f $VALUES_FILE \
    -n $NAMESPACE \
    > /dev/null 2>&1
echo "✓ Kafka deployed"
echo "   Waiting for Kafka to start..."
sleep 15
echo ""

# Deploy App
echo "3️⃣  Deploying Spring Boot Application..."
helm upgrade --install app-$ENV $CHARTS_DIR/app \
    -f $VALUES_FILE \
    --set "app.dbUrl=$(grep 'dbUrl:' $VALUES_FILE | awk -F': ' '{print $2}')" \
    --set "app.dbUser=$(grep 'dbUser:' $VALUES_FILE | awk '{print $2}')" \
    --set "app.dbPassword=$(grep 'dbPassword:' $VALUES_FILE | head -1 | awk '{print $2}')" \
    --set "app.kafkaServers=$(grep 'kafkaServers:' $VALUES_FILE | awk -F': ' '{print $2}')" \
    --set "replicaCount=$(grep 'replicas:' $VALUES_FILE | tail -1 | awk '{print $2}')" \
    -n $NAMESPACE \
    > /dev/null 2>&1
echo "✓ Application deployed"
echo ""

# Wait for deployments
echo "Waiting for all pods to be ready..."
kubectl rollout status deployment/mysql-$ENV -n $NAMESPACE --timeout=120s > /dev/null 2>&1
kubectl rollout status deployment/kafka-$ENV -n $NAMESPACE --timeout=120s > /dev/null 2>&1
kubectl rollout status deployment/app-$ENV -n $NAMESPACE --timeout=120s > /dev/null 2>&1
echo "✓ All pods are ready"
echo ""

# Display status
echo "╔════════════════════════════════════════════════════════════╗"
echo "║                  Deployment Complete ✅                    ║"
echo "╚════════════════════════════════════════════════════════════╝"
echo ""
echo "📊 Pod Status:"
kubectl get pods -n $NAMESPACE -o wide
echo ""
echo "🔌 Services:"
kubectl get svc -n $NAMESPACE
echo ""
echo "📝 Helm Releases:"
helm list -n $NAMESPACE
echo ""
echo "🎉 All components deployed successfully!"
echo ""
echo "Quick Commands:"
echo "  • View logs:    kubectl logs -f deployment/app-$ENV -n $NAMESPACE"
echo "  • Port forward: kubectl port-forward svc/app-$ENV 8080:8080 -n $NAMESPACE"
echo "  • Check status: kubectl get pods -n $NAMESPACE"
echo ""
