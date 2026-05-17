# SSA Operator Runbook v1.0

## Daily Operations

### Starting the System
```bash
cd /opt/ssa
docker compose up -d
```

### Stopping the System
```bash
docker compose down
```

### Checking Status
```bash
docker compose ps
docker compose logs --tail=100 -f relay
```

### Updating SSA
```bash
./update.sh
```

## Common Issues & Fixes

### Relay Not Starting
1. Check logs: `docker compose logs relay`
2. Verify source is actually live
3. Check RTMP destination URL is correct
4. Restart relay service: `docker compose restart relay`

### High CPU Usage
- Switch to QuickSync: `ENCODER=qsv` in `.env`
- Reduce concurrent relays
- Use lower quality preset

### QuickSync Not Working
Run:
```bash
./verify-qsv.sh
```
Follow the output to fix driver issues.

## Backup & Restore

**Backup:**
```bash
./backup.sh
```

**Restore Database:**
```bash
docker compose exec -T postgres psql -U ssa -d ssa < backup.sql
```

## Scaling Recommendations

| Hardware          | Max Concurrent Relays | Recommended Encoder |
|-------------------|-----------------------|---------------------|
| Intel N100        | 8–12                  | qsv                 |
| Ryzen 5 / i5      | 10–15                 | software            |
| Older i3 / 4 cores| 5–8                   | software            |

## Emergency Procedures

**Full System Restart:**
```bash
docker compose down
docker compose up -d
```

**Reset Everything (Nuclear Option):**
```bash
docker compose down -v
rm -rf postgres_data redis_data
docker compose up -d
```

---

**Keep this runbook handy for operations.**
