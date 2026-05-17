# SSA — Super Simple Instructions (Anyone Can Do This)

**Goal:** Get SSA running in under 10 minutes with almost zero technical knowledge.

---

## Step-by-Step (Copy & Paste)

### For Linux (Recommended)
```bash
curl -sSL https://install.ssa.dev | bash
```

### For macOS
```bash
git clone https://github.com/ssa-project/ssa.git
cd ssa
chmod +x install-mac.sh
./install-mac.sh
```

### For Windows
1. Install Docker Desktop + enable WSL2
2. Open PowerShell and run:
```powershell
git clone https://github.com/ssa-project/ssa.git
cd ssa
.\install-windows.ps1
```

### Step 3: Follow the Questions
The installer will ask you a few questions:
- Discord Bot Token (you can create one at discord.com/developers)
- Telegram Bot Token (create one with @BotFather on Telegram)
- Other settings (just press Enter for defaults if unsure)

### Step 4: You're Done!
SSA is now running automatically.

### Step 5: Start Using It

**On Discord:**
1. Invite your bot to your server
2. Type: `/ssa_help`

**On Telegram:**
1. Start a chat with your bot
2. Type: `/help`

---

## Want to Add a Stream to Monitor?

**Discord Example:**
```
/ssa_add_source twitch your_channel_name
```

**Telegram Example:**
```
/add_source twitch your_channel_name
```

SSA will now automatically start relaying when that channel goes live!

---

## Need Help?

- Read `SIMPLIFIED_INSTRUCTIONS.md` (this file)
- Check `TROUBLESHOOTING.md` if something goes wrong
- Everything is designed to be as easy as possible

---

**That's it!** You now have a powerful stream sniping system running for free on your computer.
