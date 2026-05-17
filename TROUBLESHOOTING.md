# SSA Troubleshooting Guide v1.0

## Installation Issues

**"Docker not found"**
- The installer should install it automatically.
- Manual install:
  ```bash
  curl -fsSL https://get.docker.com | sh
  sudo usermod -aG docker $USER
  newgrp docker
  ```

**Permission denied on install.sh**
```bash
chmod +x install.sh
sudo ./install.sh
```

## Runtime Issues

**Relay containers keep crashing**
- Check source URL is valid HLS/RTMP
- Verify destination RTMP key is correct
- Increase memory limit in `docker-compose.yml`

**No events from Twitch**
- Verify `TWITCH_CLIENT_ID` and `TWITCH_CLIENT_SECRET` are set
- Check that EventSub subscription was successful in logs

**QuickSync not detected**
1. Run `./verify-qsv.sh`
2. Ensure Intel GPU drivers are installed on host
3. Restart Docker after driver changes:
   ```bash
   sudo systemctl restart docker
   ```

## Performance Issues

**High CPU usage**
- Enable QuickSync (`ENCODER=qsv`)
- Lower `MAX_CONCURRENT_RELAYS`
- Use `ultrafast` preset

**High memory usage**
- Reduce number of concurrent relays
- Each relay uses ~512MB with current settings

## Getting Help

1. Check logs first:
   ```bash
   docker compose logs --tail=200 relay monitoring
   ```
2. Run verification scripts
3. Check GitHub Issues (coming soon)

---

**Most issues are resolved by checking logs + restarting the affected service.**
