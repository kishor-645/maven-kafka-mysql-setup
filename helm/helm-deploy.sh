#!/bin/bash

# Helm Deployment Script for DevOps Assignment
# Usage: ./helm-deploy.sh [dev|qa] [mysql|kafka|app|all]

ENV=${1:-dev}
COMPONENT=${2:-all}

if [[ "$ENV" != "dev" && "$ENV" != "qa" ]]; then
    echo "Error: Environment must be 'dev' or 'qa'"
    exit 1
fi

NAMESPACE="${ENV}"
VALUES_DIR="./helm/${ENV}"

echo "========================================"
echo "Deploying to Environment: $ENV"
echo "Namespace: $NAMESPACE"
echo "========================================"

# Create namespace if it doesn't exist
kubectl create namespace $NAMESPACE --dry-run=client -o yaml | kubectl apply -f -

deploy_mysql() {
    echo "Deploying MySQL to $NAMESPACE..."
    helm upgrade --install mysql-$ENV ./helm/mysql \
        -f $VALUES_DIR/mysql-values.yaml \
        -n $NAMESPACE
    echo "✓ MySQL deployed"
}

deploy_kafka() {
    echo "Deploying Kafka to $NAMESPACE..."
    helm upgrade --install kafka-$ENV ./helm/kafka \
        -f $VALUES_DIR/kafka-values.yaml \
        -n $NAMESPACE
    echo "✓ Kafka deployed"
}

deploy_app() {
    echo "Deploying Spring Boot App to $NAMESPACE..."
    helm upgrade --install app-$ENV ./helm/app \
        -f $VALUES_DIR/app-values.yaml \
        -n $NAMESPACE
    echo "✓ App deployed"
}

case $COMPONENT in
    mysql)
        deploy_mysql
        ;;
    kafka)
        deploy_kafka
        ;;
    app)
        deploy_app
        ;;
    all)
        deploy_mysql
        sleep 10
        deploy_kafka
        sleep 10
        deploy_app
        ;;
    *)
        echo "Error: Component must be 'mysql', 'kafka', 'app', or 'all'"
        exit 1
        ;;
esac

echo ""
echo "========================================"
echo "Deployment Status:"
echo "========================================"
kubectl get pods -n $NAMESPACE
echo ""
echo "Services:"
kubectl get svc -n $NAMESPACE
