#!/bin/bash
# ============================================
# SSA One-Click Installer for macOS
# Stream Snipe Agent v1.0
# ============================================

echo "=============================================="
echo "   SSA Installer for macOS"
echo "   Version 1.0"
echo "=============================================="
echo ""

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Docker is not installed."
    echo "Please install Docker Desktop for Mac from:"
    echo "https://www.docker.com/products/docker-desktop"
    echo ""
    echo "After installing Docker Desktop, run this script again."
    exit 1
fi

echo "✅ Docker detected"

# Create installation directory
INSTALL_DIR="$HOME/ssa"
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

echo "📁 Installing SSA to $INSTALL_DIR"

# Clone or copy files (in real use this would git clone)
# For now we assume files are present or we download

echo "🚀 Starting SSA..."
docker compose up -d

echo ""
echo "=============================================="
echo "✅ SSA is now running on macOS!"
echo "=============================================="
echo ""
echo "Access Grafana: http://localhost:3000"
echo ""
echo "Use Discord or Telegram bots to control SSA"
echo ""
echo "To stop: docker compose down"
echo "To update: docker compose pull && docker compose up -d"
