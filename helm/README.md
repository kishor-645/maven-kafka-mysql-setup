# Helm Chart Documentation

## Overview
This directory contains Helm charts for deploying Spring Boot application with MySQL and Kafka to Kubernetes.

### Charts Structure
```
helm/
├── mysql/              # MySQL database chart
├── kafka/              # Kafka message broker chart
├── app/                # Spring Boot application chart
├── dev/                # Development environment values
├── qa/                 # QA environment values
├── helm-deploy.sh      # Bash deployment script
├── helm-deploy.ps1     # PowerShell deployment script
└── README.md           # This file
```

## Prerequisites
- Kubernetes cluster (kind, minikube, or AKS)
- Helm 3.0+
- kubectl CLI
- 2+ GB free memory

## Quick Start

### 1. List Available Helm Charts
```bash
helm list -n dev
helm list -n qa
```

### 2. Deploy to Dev Environment

#### Using PowerShell (Windows)
```powershell
cd helm
.\helm-deploy.ps1 -Environment dev -Component all
```

#### Using Bash (Linux/Mac)
```bash
cd helm
chmod +x helm-deploy.sh
./helm-deploy.sh dev all
```

### 3. Deploy to QA Environment
```powershell
.\helm-deploy.ps1 -Environment qa -Component all
```

## Individual Component Deployment

### Deploy Only MySQL
```powershell
.\helm-deploy.ps1 -Environment dev -Component mysql
```

### Deploy Only Kafka
```powershell
.\helm-deploy.ps1 -Environment dev -Component kafka
```

### Deploy Only App
```powershell
.\helm-deploy.ps1 -Environment dev -Component app
```

## Chart Details

### MySQL Chart (`mysql/`)
- **Version**: 8.0.44
- **Service**: ClusterIP on port 3306
- **Resources**: 256Mi-512Mi memory, 100m-500m CPU
- **Health Checks**: Liveness & Readiness probes

**Default Credentials**:
- Database: `demo`
- User: `appuser`
- Password: `apppassword`

### Kafka Chart (`kafka/`)
- **Version**: 7.4.0 (Confluent Kafka)
- **Service**: ClusterIP on port 9092
- **Mode**: KRaft (no Zookeeper)
- **Resources**: 512Mi-1Gi memory, 250m-1000m CPU

**Configuration**:
- Broker ID: 1
- Listeners: PLAINTEXT://0.0.0.0:9092
- Advertised: PLAINTEXT://kafka:9092

### App Chart (`app/`)
- **Service**: ClusterIP on port 8080
- **Health Checks**: Liveness & Readiness HTTP probes
- **Environment Variables**: Database and Kafka connections

## Environment-Specific Values

### Dev Environment
- **Location**: `helm/dev/`
- **Replicas**: 1
- **Resources**: Light (256Mi/100m)
- **Autoscaling**: Disabled
- **Database**: `demo_dev`
- **Log Retention**: 24 hours

### QA Environment
- **Location**: `helm/qa/`
- **Replicas**: 2 (app), 1 (mysql/kafka)
- **Resources**: Heavy (512Mi/250m)
- **Autoscaling**: Enabled (2-5 replicas)
- **Database**: `demo_qa`
- **Log Retention**: 168 hours

## Commands Reference

### Deploy All Components
```bash
helm upgrade --install mysql-dev ./mysql -f dev/mysql-values.yaml -n dev
helm upgrade --install kafka-dev ./kafka -f dev/kafka-values.yaml -n dev
helm upgrade --install app-dev ./app -f dev/app-values.yaml -n dev
```

### Check Deployment Status
```bash
kubectl get pods -n dev
kubectl get svc -n dev
kubectl describe pod <pod-name> -n dev
```

### View Logs
```bash
kubectl logs -f deployment/sample-app -n dev
kubectl logs -f deployment/mysql -n dev
```

### Update Release
```bash
helm upgrade mysql-dev ./mysql -f dev/mysql-values.yaml -n dev
```

### Rollback Release
```bash
helm rollback mysql-dev 0 -n dev
```

### Delete Release
```bash
helm uninstall mysql-dev -n dev
```

## Customization

### Edit Values
Modify environment-specific values in:
- `helm/dev/mysql-values.yaml`
- `helm/dev/kafka-values.yaml`
- `helm/dev/app-values.yaml`
- `helm/qa/mysql-values.yaml`
- `helm/qa/kafka-values.yaml`
- `helm/qa/app-values.yaml`

### Edit Templates
Modify chart templates in:
- `mysql/templates/`
- `kafka/templates/`
- `app/templates/`

## Troubleshooting

### Pod Not Starting
```bash
kubectl describe pod <pod-name> -n dev
kubectl logs <pod-name> -n dev
```

### Service Not Accessible
```bash
kubectl get svc -n dev
kubectl port-forward svc/mysql 3306:3306 -n dev
```

### Helm Release Issues
```bash
helm list -n dev
helm status app-dev -n dev
helm get values app-dev -n dev
```

## Production Considerations

1. **Persistence**: Use PersistentVolumeClaim (PVC) instead of emptyDir
2. **Secrets Management**: Use Kubernetes Secrets or HashiCorp Vault
3. **Resource Limits**: Adjust based on actual workload
4. **High Availability**: Use multiple replicas and StatefulSets
5. **Monitoring**: Add Prometheus/Grafana for observability
6. **Backup**: Implement backup for MySQL and Kafka data

## Support

For issues or questions, refer to:
- [Helm Documentation](https://helm.sh/docs/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [Kafka Documentation](https://kafka.apache.org/)
- [MySQL Documentation](https://dev.mysql.com/doc/)
