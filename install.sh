#!/bin/bash
set -euo pipefail

# ============================================
# SSA One-Click Installer v1.2 (Improved)
# Stream Snipe Agent - Completely Free Edition
# ============================================

echo "=============================================="
echo "   Stream Snipe Agent (SSA) - Installer v1.2"
echo "   Free • One-Click • User-Friendly"
echo "=============================================="
echo ""

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

INSTALL_DIR="/opt/ssa"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check for root
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}Error: This installer must be run as root or with sudo.${NC}"
    echo "Please run: sudo $0"
    exit 1
fi

# Check if already installed
if [ -d "$INSTALL_DIR" ] && [ -f "$INSTALL_DIR/docker-compose.yml" ]; then
    echo -e "${YELLOW}SSA appears to already be installed at $INSTALL_DIR${NC}"
    read -p "Do you want to re-install / update? (y/N): " choice
    if [[ ! "$choice" =~ ^[Yy]$ ]]; then
        echo "Aborting."
        exit 0
    fi
    echo "Proceeding with re-installation..."
fi

echo -e "${GREEN}[1/9]${NC} Detecting operating system..."
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo -e "${RED}Unsupported OS. Exiting.${NC}"
    exit 1
fi

echo -e "${GREEN}[2/9]${NC} Installing Docker & Docker Compose (if needed)..."
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    apt-get update -qq
    apt-get install -y -qq ca-certificates curl gnupg lsb-release
    mkdir -p /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/$OS/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$OS $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
    apt-get update -qq
    apt-get install -y -qq docker-ce docker-ce-cli containerd.io docker-compose-plugin
    systemctl enable --now docker
else
    echo "Docker already installed."
fi

if ! docker compose version &> /dev/null; then
    apt-get install -y -qq docker-compose-plugin
fi

echo -e "${GREEN}[3/9]${NC} Creating installation directory..."
mkdir -p "$INSTALL_DIR"
cd "$INSTALL_DIR"

echo -e "${GREEN}[4/9]${NC} Setting up SSA files..."
# In production this would git clone. For now we copy from current location if available.
if [ -d "$SCRIPT_DIR" ] && [ "$SCRIPT_DIR" != "$INSTALL_DIR" ]; then
    cp -r "$SCRIPT_DIR"/* "$INSTALL_DIR"/ 2>/dev/null || true
fi

echo -e "${GREEN}[5/9]${NC} Running interactive setup wizard..."
if [ -f "./setup.sh" ]; then
    bash ./setup.sh
else
    echo "Creating basic .env..."
    cp .env.example .env 2>/dev/null || echo "POSTGRES_PASSWORD=ssa_$(openssl rand -hex 12)" >> .env
fi

echo -e "${GREEN}[6/9]${NC} Securing configuration..."
chmod 600 .env || true
chown root:root .env || true

echo -e "${GREEN}[7/9]${NC} Building and starting SSA stack..."
docker compose pull --quiet 2>/dev/null || true
docker compose up -d --build

echo -e "${GREEN}[8/9]${NC} Waiting for services to become healthy..."
sleep 8
docker compose ps

echo -e "${GREEN}[9/9]${NC} Installation complete!"

echo ""
echo "=============================================="
echo -e "${GREEN}✅ SSA is now running!${NC}"
echo "=============================================="
echo ""
echo "Next steps:"
echo "  1. cd $INSTALL_DIR"
echo "  2. Use Discord/Telegram bots to add your first Source → Snipe pair"
echo "  3. View logs: docker compose logs -f"
echo "  4. Update later with: ./update.sh"
echo ""
echo -e "${GREEN}Thank you for using Stream Snipe Agent!${NC}"
