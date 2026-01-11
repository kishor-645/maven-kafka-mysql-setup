# Helm Deployment Checklist

Complete this checklist to deploy using Helm to dev and qa environments.

## Pre-Deployment (One Time)

- [ ] Kubernetes cluster running (kind, minikube, or AKS)
- [ ] `helm` CLI installed (`helm version`)
- [ ] `kubectl` CLI installed (`kubectl version`)
- [ ] Docker image built: `./docker/build.ps1`
- [ ] Image loaded to cluster: `kind load docker-image sample-app:test`

## Building Docker Image

```powershell
cd docker
.\build.ps1
# Expected output: Successfully tagged myregistry/sample-app:latest
```

## Deploy to Dev Environment

### Step 1: Navigate to Helm Directory
```powershell
cd helm
```

### Step 2: Create Namespace
```powershell
kubectl create namespace dev
```

### Step 3: Deploy All Components
```powershell
.\helm-deploy.ps1 -Environment dev -Component all
```

### Step 4: Verify Deployment
```bash
# Check pods
kubectl get pods -n dev
# Expected: 3 pods in "1/1 Running" state

# Check services
kubectl get svc -n dev

# Check events
kubectl get events -n dev
```

### Step 5: Verify Component Connectivity
```bash
# Port forward MySQL
kubectl port-forward svc/mysql-dev 3306:3306 -n dev &

# Port forward Kafka
kubectl port-forward svc/kafka-dev 9092:9092 -n dev &

# Port forward App
kubectl port-forward svc/sample-app-dev 8080:8080 -n dev &

# Test MySQL
mysql -h localhost -u appuser -papppassword -e "SHOW DATABASES;"

# Test App
curl http://localhost:8080/api/hello
```

## Deploy to QA Environment

### Step 1: Create Namespace
```powershell
kubectl create namespace qa
```

### Step 2: Deploy All Components
```powershell
.\helm-deploy.ps1 -Environment qa -Component all
```

### Step 3: Verify Deployment
```bash
kubectl get pods -n qa
kubectl get svc -n qa
```

## Post-Deployment Verification

### Check Release Status
```bash
helm list -n dev
helm list -n qa
helm status app-dev -n dev
helm status app-qa -n qa
```

### Check Pod Logs
```bash
# App logs
kubectl logs deployment/sample-app-dev -n dev

# MySQL logs
kubectl logs deployment/mysql-dev -n dev

# Kafka logs
kubectl logs deployment/kafka-dev -n dev
```

### Check Resource Usage
```bash
kubectl top pods -n dev
kubectl top nodes
```

## Troubleshooting Checklist

### Pods Not Starting?
- [ ] Check pod status: `kubectl describe pod <pod-name> -n dev`
- [ ] Check logs: `kubectl logs <pod-name> -n dev`
- [ ] Check events: `kubectl get events -n dev --sort-by='.lastTimestamp'`

### Service Not Accessible?
- [ ] Check service exists: `kubectl get svc -n dev`
- [ ] Check endpoints: `kubectl get endpoints -n dev`
- [ ] Port forward and test locally

### Helm Deployment Failed?
- [ ] Check Helm status: `helm status app-dev -n dev`
- [ ] Check chart syntax: `helm lint mysql kafka app`
- [ ] View rendered templates: `helm template app-dev ./app -f dev/app-values.yaml`

### Database Connection Issues?
- [ ] Verify MySQL is running: `kubectl get pod -l app=mysql -n dev`
- [ ] Test connection: `kubectl exec -it <mysql-pod> -n dev -- mysql -u root -p`
- [ ] Check DNS: `kubectl exec -it <pod> -n dev -- nslookup mysql`

## Rollback Checklist

### If Deployment Fails

#### Option 1: Rollback Helm Release
```bash
# View release history
helm history app-dev -n dev

# Rollback to previous version
helm rollback app-dev 0 -n dev
```

#### Option 2: Delete and Redeploy
```bash
# Delete release
helm uninstall app-dev -n dev

# Redeploy
.\helm-deploy.ps1 -Environment dev -Component app
```

## Scale Application

### Horizontal Scaling (Dev)
```bash
kubectl scale deployment sample-app-dev --replicas=3 -n dev
```

### Auto-Scaling (QA - Already Enabled)
```bash
# Check HPA status
kubectl get hpa -n qa

# View current scaling
kubectl top pods -n qa
```

## Update Deployment

### Update Application Image
```bash
# Rebuild Docker image with new version
cd docker
.\build.ps1 -ImageTag v2.0

# Update values
# Edit: helm/app/values.yaml or helm/dev/app-values.yaml

# Redeploy
helm upgrade app-dev ./app -f dev/app-values.yaml -n dev
```

### Update Configuration
```bash
# Edit values file
# Example: helm/dev/app-values.yaml

# Upgrade release
helm upgrade app-dev ./app -f dev/app-values.yaml -n dev
```

## Cleanup (When Done)

### Delete Dev Environment
```bash
helm uninstall mysql-dev -n dev
helm uninstall kafka-dev -n dev
helm uninstall app-dev -n dev
kubectl delete namespace dev
```

### Delete QA Environment
```bash
helm uninstall mysql-qa -n qa
helm uninstall kafka-qa -n qa
helm uninstall app-qa -n qa
kubectl delete namespace qa
```

## Quick Commands Reference

```bash
# List all releases
helm list -A

# Check specific release
helm status app-dev -n dev

# Get release values
helm get values app-dev -n dev

# Get manifest
helm get manifest app-dev -n dev

# Lint charts
helm lint mysql kafka app

# Template chart
helm template app-dev ./app -f dev/app-values.yaml

# Dry run
helm upgrade --install app-dev ./app -f dev/app-values.yaml --dry-run -n dev

# Watch deployment
kubectl rollout status deployment/sample-app-dev -n dev

# Stream logs
kubectl logs -f deployment/sample-app-dev -n dev

# Interactive shell in pod
kubectl exec -it <pod-name> -n dev -- /bin/bash
```

## Validation Points

### Development Environment Ready?
- [ ] 3 pods running (mysql, kafka, app)
- [ ] 3 services created
- [ ] All pods in "Running" state
- [ ] No pods in "Pending" or "CrashLoop" state
- [ ] App responds to HTTP requests
- [ ] Database is accessible
- [ ] Kafka broker is responsive

### QA Environment Ready?
- [ ] 4 pods running (1 mysql, 1 kafka, 2 app)
- [ ] All pods in "Running" state
- [ ] App replicas scaling correctly
- [ ] HPA enabled and working
- [ ] No resource warnings
- [ ] Monitoring metrics available

## Sign-Off

- [ ] Helm charts validated
- [ ] Dev environment deployed and verified
- [ ] QA environment deployed and verified
- [ ] All services accessible
- [ ] All health checks passing
- [ ] Ready for production deployment

---

**Status**: Ready for Deployment ✅

For detailed information, see `HELM-DEPLOYMENT-GUIDE.md` and `helm/README.md`
