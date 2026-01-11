# Helm Deployment Guide - DevOps Assignment

## Quick Summary
This guide explains how to deploy Spring Boot + MySQL + Kafka using Helm to dev/qa environments.

## Directory Structure
```
mycode/
├── helm/
│   ├── mysql/
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   └── templates/
│   │       ├── deployment.yaml
│   │       ├── service.yaml
│   │       └── secret.yaml
│   ├── kafka/
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   └── templates/
│   │       ├── deployment.yaml
│   │       └── service.yaml
│   ├── app/
│   │   ├── Chart.yaml
│   │   ├── values.yaml
│   │   └── templates/
│   │       ├── deployment.yaml
│   │       ├── service.yaml
│   │       ├── configmap.yaml
│   │       └── secret.yaml
│   ├── dev/
│   │   ├── mysql-values.yaml
│   │   ├── kafka-values.yaml
│   │   └── app-values.yaml
│   ├── qa/
│   │   ├── mysql-values.yaml
│   │   ├── kafka-values.yaml
│   │   └── app-values.yaml
│   ├── helm-deploy.ps1      (PowerShell script)
│   ├── helm-deploy.sh       (Bash script)
│   └── README.md            (Full documentation)
```

## Quick Start (3 Commands)

### 1. Navigate to Helm Directory
```powershell
cd mycode/helm
```

### 2. Deploy to Dev Environment (All Components)
```powershell
.\helm-deploy.ps1 -Environment dev -Component all
```

### 3. Verify Deployment
```bash
kubectl get pods -n dev
kubectl get svc -n dev
```

## Environment Details

### Dev Environment
- **Namespace**: `dev`
- **Resources**: Light (1 pod each)
- **Database**: `demo_dev`
- **Replicas**: 1 for app, MySQL, Kafka
- **Autoscaling**: Disabled

### QA Environment
- **Namespace**: `qa`
- **Resources**: Medium (2+ pods)
- **Database**: `demo_qa`
- **Replicas**: 2 for app, 1 for MySQL/Kafka
- **Autoscaling**: Enabled (2-5 app replicas)

## Deployment Options

### Deploy Everything to Dev
```powershell
.\helm-deploy.ps1 -Environment dev -Component all
```

### Deploy Individual Components to Dev
```powershell
.\helm-deploy.ps1 -Environment dev -Component mysql
.\helm-deploy.ps1 -Environment dev -Component kafka
.\helm-deploy.ps1 -Environment dev -Component app
```

### Deploy Everything to QA
```powershell
.\helm-deploy.ps1 -Environment qa -Component all
```

### Deploy Individual Components to QA
```powershell
.\helm-deploy.ps1 -Environment qa -Component mysql
.\helm-deploy.ps1 -Environment qa -Component kafka
.\helm-deploy.ps1 -Environment qa -Component app
```

## Manual Helm Commands (Advanced)

### Deploy MySQL to Dev
```bash
helm upgrade --install mysql-dev ./mysql \
  -f dev/mysql-values.yaml \
  -n dev
```

### Deploy Kafka to Dev
```bash
helm upgrade --install kafka-dev ./kafka \
  -f dev/kafka-values.yaml \
  -n dev
```

### Deploy App to Dev
```bash
helm upgrade --install app-dev ./app \
  -f dev/app-values.yaml \
  -n dev
```

### Check Release Status
```bash
helm list -n dev
helm status app-dev -n dev
helm get values app-dev -n dev
```

### Rollback Release
```bash
helm rollback app-dev 0 -n dev  # Rollback to previous version
```

### Delete Release
```bash
helm uninstall app-dev -n dev
helm uninstall kafka-dev -n dev
helm uninstall mysql-dev -n dev
```

## Verification Commands

### Check Pods
```bash
kubectl get pods -n dev
kubectl describe pod <pod-name> -n dev
kubectl logs <pod-name> -n dev
```

### Check Services
```bash
kubectl get svc -n dev
kubectl get endpoints -n dev
```

### Port Forward for Local Testing
```bash
# Forward MySQL
kubectl port-forward svc/mysql-dev 3306:3306 -n dev

# Forward App
kubectl port-forward svc/sample-app-dev 8080:8080 -n dev

# Forward Kafka
kubectl port-forward svc/kafka-dev 9092:9092 -n dev
```

## Values Customization

### Default Values (Base)
- Location: `mysql/values.yaml`, `kafka/values.yaml`, `app/values.yaml`
- Used as defaults for all deployments

### Environment-Specific Overrides
- Dev: `dev/mysql-values.yaml`, `dev/kafka-values.yaml`, `dev/app-values.yaml`
- QA: `qa/mysql-values.yaml`, `qa/kafka-values.yaml`, `qa/app-values.yaml`

### To Modify Values
1. Edit the corresponding `.yaml` file
2. Run deployment again: `helm upgrade --install <release> <chart> -f <values.yaml>`

## Application Connection Strings

### Inside Kubernetes (Pod-to-Pod)
- **MySQL**: `jdbc:mysql://mysql:3306/demo_dev` (dev)
- **Kafka**: `kafka:9092` (dev)
- **App**: `http://sample-app:8080` (dev)

### Port Forward (From Local Machine)
- **MySQL**: `localhost:3306`
- **Kafka**: `localhost:9092`
- **App**: `localhost:8080`

## Database Initialization

### Connect to MySQL
```bash
kubectl port-forward svc/mysql-dev 3306:3306 -n dev
mysql -h localhost -u appuser -p  # password: apppassword
```

### Check Database
```sql
SHOW DATABASES;
USE demo_dev;
SHOW TABLES;
```

## Troubleshooting

### Deployment Stuck
```bash
kubectl describe pod <pod-name> -n dev
kubectl get events -n dev --sort-by='.lastTimestamp'
```

### Pod CrashLoopBackOff
```bash
kubectl logs <pod-name> --previous -n dev
```

### Service Not Accessible
```bash
kubectl get svc -n dev
kubectl get endpoints -n dev
```

### Helm Release Error
```bash
helm list -n dev
helm status <release> -n dev
helm history <release> -n dev
```

## CI/CD Integration

### GitHub Actions Example
```yaml
- name: Deploy with Helm
  run: |
    helm upgrade --install app-dev ./helm/app \
      -f ./helm/dev/app-values.yaml \
      -n dev
```

## Production Hardening

1. **Use PersistentVolumeClaim** instead of emptyDir
2. **Enable RBAC** for security
3. **Configure NetworkPolicies** for network isolation
4. **Add Monitoring** (Prometheus + Grafana)
5. **Implement Backup** strategy
6. **Use Private Container Registry**
7. **Enable Pod Security Policies**

## References

- `helm/README.md` - Detailed Helm documentation
- `../docker/Dockerfile` - Docker image build process
- `../app/` - Spring Boot application source
