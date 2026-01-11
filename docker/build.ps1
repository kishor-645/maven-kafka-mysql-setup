param(
    [string]$Tag = "sample-app:local"
)
Write-Host "Building Docker image with tag: $Tag (using repo root as context)"
$Root = Resolve-Path "$(Join-Path $PSScriptRoot '..')"
docker build -f "$($Root)\docker\Dockerfile" -t $Tag $Root
