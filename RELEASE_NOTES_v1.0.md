# SSA v1.0 Release Notes

**Release Date:** May 17, 2026  
**Status:** v1.0 Released - Production Ready

## What's New in v1.0

### Core Features
- ✅ Complete autonomous monitoring + relay system
- ✅ One-click installers for **Linux, macOS, and Windows**
- ✅ Real-time Twitch EventSub + YouTube polling
- ✅ Dynamic FFmpeg relay with auto start/stop
- ✅ **Intel QuickSync** (Linux) + **Apple VideoToolbox** (macOS) hardware acceleration
- ✅ Discord + Telegram bot control (Excellent UX)
- ✅ Expanded Config Service
- ✅ Full observability (Prometheus + Grafana)

### Major Improvements
- **CPU Optimization**: Ultrafast preset + thread limiting + QuickSync support
- **Security**: Non-root containers, encrypted .env, device isolation
- **User Experience**: True one-command installation + guided setup
- **Reliability**: Health checks, auto-restart, graceful shutdown

### Performance
- **QuickSync** (Linux): **< 8%** CPU per relay
- **VideoToolbox** (macOS): **< 10%** CPU per relay
- Software mode: 12–25% CPU per relay
- Memory: ~512MB per active relay

## Breaking Changes from Beta
- None — fully backward compatible

## Known Limitations
- Single server deployment only (multi-node in future version)
- Max ~15 concurrent relays on modest hardware
- YouTube detection is polling-based (not real-time)

## Upgrade Instructions
```bash
cd /opt/ssa
./update.sh
```

## Contributors
Built with ❤️ using Grok + xAI infrastructure

---

**SSA v1.0 — The most user-friendly, completely free stream sniping system available.**
