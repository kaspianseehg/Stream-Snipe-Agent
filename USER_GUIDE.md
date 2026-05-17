# SSA User Guide v1.0

## Welcome to Stream Snipe Agent

SSA is a completely free, autonomous system that monitors live streams on YouTube, Twitch, Rumble, and more, then automatically relays them to your Snipe channels.

## Quick Start (5 Minutes)

### 1. Installation

**Linux (Recommended):**
```bash
curl -sSL https://install.ssa.dev | bash
```

**macOS:**
```bash
git clone https://github.com/ssa-project/ssa.git
cd ssa
chmod +x install-mac.sh
./install-mac.sh
```

**Windows:**
```powershell
git clone https://github.com/ssa-project/ssa.git
cd ssa
.\install-windows.ps1
```

### 2. Configuration
The installer will ask you for:
- Discord Bot Token
- Telegram Bot Token
- Platform API keys (YouTube, Twitch)
- Snipe destination RTMP URLs

### 3. Basic Usage

**Via Discord:**
```
/ssa_status
/ssa_add_source twitch your_channel_name
```

**Via Telegram:**
```
/status
/add_source twitch your_channel_name
```

### 4. Enable Hardware Acceleration (Recommended)

**Linux (Intel CPUs):**
```bash
./verify-qsv.sh
# If successful, set in .env:
ENCODER=qsv
```

**macOS:**
```env
# Set in .env:
ENCODER=videotoolbox
```

Then restart:
```bash
./update.sh
```

## Common Workflows

### Adding a New Source → Snipe Pair
1. Use the bot command to add the source
2. Configure the destination RTMP in the dashboard or `.env`
3. SSA automatically starts relaying when the source goes live

### Monitoring Performance
- Grafana: http://your-server:3000
- Logs: `docker compose logs -f relay`

## Tips for Best Performance
- Use QuickSync when possible (`ENCODER=qsv`)
- Keep `MAX_CONCURRENT_RELAYS=10` or lower on modest hardware
- Use stable wired internet connection

---

**You're ready to snipe streams!**
