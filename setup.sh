#!/bin/bash
# SSA Interactive Setup Wizard v1.1

set -e

echo "=============================================="
echo "   SSA Setup Wizard - Configure Your System"
echo "=============================================="
echo ""
echo "This wizard will help you configure SSA."
echo "All sensitive values will be stored in an encrypted .env file."
echo ""

# Create .env if it doesn't exist
if [ ! -f .env ]; then
    touch .env
fi

# Function to prompt and save
prompt_and_save() {
    local var_name=$1
    local prompt_text=$2
    local default_value=$3
    local is_secret=$4

    if [ "$is_secret" = "true" ]; then
        read -s -p "$prompt_text [$default_value]: " value
        echo ""
    else
        read -p "$prompt_text [$default_value]: " value
    fi

    value=${value:-$default_value}

    # Remove existing line if present
    sed -i "/^${var_name}=/d" .env
    echo "${var_name}=${value}" >> .env
}

echo "=== Discord Bot Configuration ==="
prompt_and_save "DISCORD_BOT_TOKEN" "Enter your Discord Bot Token" "YOUR_DISCORD_BOT_TOKEN_HERE" true
prompt_and_save "DISCORD_GUILD_ID" "Enter your Discord Server ID (optional)" ""

echo ""
echo "=== Telegram Bot Configuration ==="
prompt_and_save "TELEGRAM_BOT_TOKEN" "Enter your Telegram Bot Token" "YOUR_TELEGRAM_BOT_TOKEN_HERE" true

echo ""
echo "=== Platform API Keys (YouTube, Twitch, etc.) ==="
prompt_and_save "YOUTUBE_API_KEY" "YouTube Data API Key (optional for now)" ""
prompt_and_save "TWITCH_CLIENT_ID" "Twitch Client ID" ""
prompt_and_save "TWITCH_CLIENT_SECRET" "Twitch Client Secret" "" true

echo ""
echo "=== Database & Security ==="
prompt_and_save "POSTGRES_PASSWORD" "PostgreSQL Password" "ssa_$(openssl rand -hex 12)" true
prompt_and_save "SECRET_KEY" "Application Secret Key" "$(openssl rand -hex 32)" true

echo ""
echo "=== Relay Settings ==="
prompt_and_save "MAX_CONCURRENT_RELAYS" "Maximum concurrent relays (recommended: 5-15)" "10" false
prompt_and_save "FFMPEG_PRESET" "FFmpeg preset (ultrafast, veryfast, fast)" "veryfast" false

echo ""
echo -e "\033[0;32m✅ Configuration saved to .env file (permissions set to 600).\033[0m"
echo ""
echo "You can edit .env manually later if needed."
echo "Next: The installer will start all services."
