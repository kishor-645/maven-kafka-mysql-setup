# Production Deployment Code - DevOps Assignment

**This directory contains all essential files for production deployment with Helm and Kubernetes.**

## 🚀 Quick Start - Choose Your Deployment Method

### Option 1: Helm Deployment (Recommended)
```powershell
# Navigate to helm directory
cd helm

# Deploy all components to dev environment
.\helm-deploy.ps1 -Environment dev -Component all

# Verify
kubectl get pods -n dev
```

### Option 2: Plain Kubernetes Manifests
```bash
# Deploy all components
kubectl apply -f simple-deploy.yaml

# Verify
kubectl get pods -n app
```

## 📁 Directory Structure

```
mycode/
├── helm/                       ← Helm charts (RECOMMENDED)
│   ├── mysql/                  ← MySQL chart
│   ├── kafka/                  ← Kafka chart
│   ├── app/                    ← Spring Boot app chart
│   ├── dev/                    ← Dev environment values
│   ├── qa/                     ← QA environment values
│   ├── helm-deploy.ps1         ← Deployment script (Windows)
│   ├── helm-deploy.sh          ← Deployment script (Linux)
│   └── README.md               ← Helm documentation
├── simple-deploy.yaml          ← Plain K8s manifest (alternative)
├── docker/
│   ├── Dockerfile              ← Multi-stage build
│   └── build.ps1               ← Build helper (Windows)
├── app/                        ← Spring Boot source
│   └── sample-spring-boot-app/
│       └── src/
├── pom.xml                     ← Maven config
├── .github/
│   └── workflows/
│       └── deploy.yml          ← CI/CD pipeline
├── .gitignore
├── .dockerignore
├── HELM-DEPLOYMENT-GUIDE.md    ← Helm quick start
└── HELM-IMPLEMENTATION-SUMMARY.md ← Helm details
```

## 📦 What's Included

### Helm Charts (Production-Grade)
- **3 independent charts**: MySQL, Kafka, Spring Boot App
- **Environment configs**: Separate dev/qa values
- **Automation**: PowerShell and Bash deployment scripts
- **Health checks**: Liveness and readiness probes
- **Resource limits**: CPU and memory constraints
- **Secret management**: Kubernetes Secrets for passwords

### Plain Kubernetes (Alternative)
- **simple-deploy.yaml**: Single manifest with all 3 components
- **Fast deployment**: Single kubectl apply command
- **Good for testing**: No Helm complexity

### Supporting Files
- **Dockerfile**: Multi-stage build with non-root user
- **Spring Boot App**: Java 17, Maven-based
- **GitHub Actions**: CI/CD automation
- **Build Scripts**: Windows PowerShell helpers

## 🎯 Deployment Options

### ✅ Helm Deployment (Recommended)

**Deploy to Dev Environment:**
```powershell
cd helm
.\helm-deploy.ps1 -Environment dev -Component all
```

**Deploy to QA Environment:**
```powershell
cd helm
.\helm-deploy.ps1 -Environment qa -Component all
```

**Deploy Individual Components:**
```powershell
# MySQL only
.\helm-deploy.ps1 -Environment dev -Component mysql

# Kafka only
.\helm-deploy.ps1 -Environment dev -Component kafka

# App only
.\helm-deploy.ps1 -Environment dev -Component app
```

**Advantages:**
- Environment-specific configurations
- Automatic dependency ordering
- Easy upgrades and rollbacks
- Production-grade templating
- Health checks included

### Alternative: Plain Kubernetes Manifests

**Deploy all components:**
```bash
kubectl apply -f simple-deploy.yaml
```

**Advantages:**
- Single command deployment
- No external dependencies
- Good for testing/development
- Simple and straightforward

Expected result:
```
pod/sample-app    1/1 Running
pod/mysql         1/1 Running
pod/kafka         1/1 Running
```

## Testing

```bash
# App endpoint
kubectl exec -n app deployment/sample-app -- curl http://localhost:8080/api/hello

# MySQL
kubectl exec -n app deployment/mysql -- mysql -u root -proot123 -e "SELECT VERSION();"
```

## CI/CD

Configure GitHub Secrets:
- `REGISTRY_URL`: Docker registry
- `REGISTRY_USERNAME` / `REGISTRY_PASSWORD`: Credentials
- `KUBE_CONFIG`: Cluster access

Push to `main` branch to trigger automated deployment.

---

**This is the clean, production-ready code. Everything else in the parent directory is documentation and reference material.**
