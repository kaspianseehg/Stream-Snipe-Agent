#!/bin/bash
set -euo pipefail

echo "=============================================="
echo "   SSA Update Script v1.1"
echo "=============================================="

INSTALL_DIR="/opt/ssa"
cd "$INSTALL_DIR"

echo "Pulling latest images and restarting services..."
docker compose pull
docker compose up -d --build

echo ""
echo -e "\033[0;32m✅ SSA has been updated and restarted successfully!\033[0m"
echo ""
docker compose ps
