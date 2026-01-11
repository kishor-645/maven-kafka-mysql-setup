# Helm Deployment Script for PowerShell
# Usage: .\helm-deploy.ps1 -Environment dev -Component all

param(
    [ValidateSet("dev", "qa")]
    [string]$Environment = "dev",
    
    [ValidateSet("mysql", "kafka", "app", "all")]
    [string]$Component = "all"
)

$Namespace = $Environment
$ValuesDir = "./helm/$Environment"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Deploying to Environment: $Environment" -ForegroundColor Cyan
Write-Host "Namespace: $Namespace" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Create namespace if it doesn't exist
kubectl create namespace $Namespace --dry-run=client -o yaml | kubectl apply -f -

function Deploy-MySQL {
    Write-Host "Deploying MySQL to $Namespace..." -ForegroundColor Yellow
    helm upgrade --install mysql-$Environment ./helm/mysql `
        -f $ValuesDir/mysql-values.yaml `
        -n $Namespace
    Write-Host "✓ MySQL deployed" -ForegroundColor Green
}

function Deploy-Kafka {
    Write-Host "Deploying Kafka to $Namespace..." -ForegroundColor Yellow
    helm upgrade --install kafka-$Environment ./helm/kafka `
        -f $ValuesDir/kafka-values.yaml `
        -n $Namespace
    Write-Host "✓ Kafka deployed" -ForegroundColor Green
}

function Deploy-App {
    Write-Host "Deploying Spring Boot App to $Namespace..." -ForegroundColor Yellow
    helm upgrade --install app-$Environment ./helm/app `
        -f $ValuesDir/app-values.yaml `
        -n $Namespace
    Write-Host "✓ App deployed" -ForegroundColor Green
}

switch ($Component) {
    "mysql" { Deploy-MySQL }
    "kafka" { Deploy-Kafka }
    "app" { Deploy-App }
    "all" {
        Deploy-MySQL
        Start-Sleep -Seconds 10
        Deploy-Kafka
        Start-Sleep -Seconds 10
        Deploy-App
    }
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Deployment Status:" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
kubectl get pods -n $Namespace
Write-Host ""
Write-Host "Services:" -ForegroundColor Cyan
kubectl get svc -n $Namespace
