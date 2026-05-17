# SSA v1.0 — Deployment Instructions

## Prerequisites

- Ubuntu 22.04 / 24.04 or Debian 12 (recommended)
- 4+ CPU cores, 8GB+ RAM (Intel CPU with QuickSync recommended)
- Stable internet connection (good upload speed)
- Root/sudo access

---

## Method 1: One-Command Installation (Recommended)

```bash
curl -sSL https://install.ssa.dev | bash
```

This will:
1. Install Docker + Docker Compose
2. Run the interactive setup wizard
3. Start all services automatically

---

## Method 2: Manual Installation

```bash
# 1. Clone the repository
git clone https://github.com/ssa-project/ssa.git
cd ssa

# 2. Make scripts executable
chmod +x install.sh setup.sh update.sh verify-qsv.sh backup.sh

# 3. Run installer
sudo ./install.sh
```

---

## Post-Installation Steps

### 1. Verify Installation
```bash
cd /opt/ssa
docker compose ps
```

All services should show **Up**.

### 2. (Optional but Recommended) Enable QuickSync
```bash
./verify-qsv.sh
```

If successful, edit `.env`:
```env
ENCODER=qsv
```
Then restart:
```bash
./update.sh
```

### 3. Configure Bots
- Invite your Discord bot using the token from setup
- Start chatting with your Telegram bot

### 4. Add Your First Source
**Discord:**
```
/ssa_add_source twitch your_channel_name
```

**Telegram:**
```
/add_source twitch your_channel_name
```

---

## Production Deployment (Advanced)

For hardened production use:

```bash
cd /opt/ssa
docker compose -f docker-compose.prod.yml up -d
```

This version includes:
- Strict resource limits
- `restart: always`
- Pre-built image references
- Better security posture

---

## Useful Commands

| Command                        | Purpose                          |
|--------------------------------|----------------------------------|
| `docker compose ps`            | Check service status             |
| `docker compose logs -f relay` | View relay logs                  |
| `./update.sh`                  | Update SSA to latest version     |
| `./backup.sh`                  | Create database backup           |
| `./verify-qsv.sh`              | Check QuickSync availability     |
| `docker compose down`          | Stop all services                |

---

## Accessing the Dashboard

- **Grafana**: http://your-server-ip:3000 (default: admin/admin)
- **Import** the custom dashboard from `config/grafana-dashboard.json`

---

## Next Steps After Deployment

1. Add your Source channels via bots
2. Configure your Snipe RTMP destinations
3. Monitor performance in Grafana
4. Enjoy automatic stream sniping!

---

**Need help?** Check `TROUBLESHOOTING.md` or `OPERATOR_RUNBOOK.md`
