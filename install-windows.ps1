# ============================================
# SSA One-Click Installer for Windows (PowerShell)
# Stream Snipe Agent v1.0
# ============================================

Write-Host "==============================================" -ForegroundColor Cyan
Write-Host "   SSA Installer for Windows (PowerShell)" -ForegroundColor Cyan
Write-Host "   Version 1.0" -ForegroundColor Cyan
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host ""

# Check if Docker is installed
try {
    docker --version | Out-Null
    Write-Host "✅ Docker detected" -ForegroundColor Green
} catch {
    Write-Host "Docker is not installed or not in PATH." -ForegroundColor Red
    Write-Host "Please install Docker Desktop for Windows from:" -ForegroundColor Yellow
    Write-Host "https://www.docker.com/products/docker-desktop" -ForegroundColor Yellow
    Write-Host ""
    Write-Host "After installing, enable WSL2 backend and run this script again." -ForegroundColor Yellow
    exit 1
}

$installDir = "$env:USERPROFILE\ssa"
New-Item -ItemType Directory -Force -Path $installDir | Out-Null
Set-Location $installDir

Write-Host "📁 Installing SSA to $installDir" -ForegroundColor Green

# Start SSA
Write-Host "🚀 Starting SSA..." -ForegroundColor Green
docker compose up -d

Write-Host ""
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host "✅ SSA is now running on Windows!" -ForegroundColor Green
Write-Host "==============================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Access Grafana: http://localhost:3000" -ForegroundColor Yellow
Write-Host ""
Write-Host "Use Discord or Telegram bots to control SSA" -ForegroundColor Yellow
Write-Host ""
Write-Host "To stop: docker compose down" -ForegroundColor Yellow
Write-Host "To update: docker compose pull; docker compose up -d" -ForegroundColor Yellow
