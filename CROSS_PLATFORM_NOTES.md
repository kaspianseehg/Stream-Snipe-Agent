# SSA Cross-Platform Support (Mac & Windows)

## Current Status (v1.0)

**SSA v1.0 is primarily designed for Linux** (Ubuntu/Debian recommended).

### Can it run on Mac and Windows?

| Platform   | Status          | Difficulty | Notes |
|------------|------------------|------------|-------|
| **Linux**  | ✅ Native        | Easy       | Full support + QuickSync |
| **macOS**  | ⚠️ Possible      | Medium     | Docker Desktop + limitations |
| **Windows**| ⚠️ Possible      | Medium-Hard| Docker Desktop + WSL2 |

---

## macOS Support

### Requirements
- Docker Desktop for Mac
- Apple Silicon (M1/M2/M3) or Intel Mac

### Limitations & Optimizations
- **No QuickSync** — Use `ENCODER=videotoolbox` instead (Apple's hardware encoder)
- The `install.sh` bash script may need adjustments
- `/dev/dri` device passthrough doesn't work the same way
- Set `ENCODER=videotoolbox` in `.env` for best macOS performance

### How to Run on macOS

1. Install Docker Desktop
2. Clone the repo:
   ```bash
   git clone https://github.com/ssa-project/ssa.git
   cd ssa
   ```
3. Manually run:
   ```bash
   docker compose up -d
   ```
4. Use `docker-compose.prod.yml` for better compatibility

**Note:** Some features (especially hardware acceleration) will be limited.

---

## Windows Support

### Requirements
- Docker Desktop for Windows
- WSL2 backend enabled (recommended)

### Limitations
- QuickSync not supported (use software encoding)
- Path issues with Docker volumes
- The bash installer (`install.sh`) will not work directly

### How to Run on Windows

1. Install Docker Desktop + enable WSL2
2. Use WSL2 terminal (Ubuntu)
3. Clone and run:
   ```bash
   git clone https://github.com/ssa-project/ssa.git
   cd ssa
   docker compose up -d
   ```

**Recommendation:** Use WSL2 + Ubuntu for best experience on Windows.

---

## Future Plans (v1.1+)

- Native macOS support with Apple Silicon VideoToolbox
- Windows-native installer (PowerShell)
- Cross-platform hardware acceleration detection
- Better Docker Desktop compatibility

---

**Current Recommendation:**

For the best experience with SSA v1.0, use **Linux** (especially Intel-based mini-PCs or NUCs).

Mac and Windows are possible but require manual setup and lose some features (especially QuickSync).
