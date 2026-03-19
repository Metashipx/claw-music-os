#!/bin/bash
set -e

# Claw Music Manager — One-Command Installer
# curl -sSL https://clawmusicmanager.com/install | bash

REPO="https://github.com/Metashipx/claw-music-os.git"
INSTALL_DIR="$HOME/.claw-music-manager"
STATE_DIR="$HOME/.claw-music-data"

echo ""
echo "  🎵  Claw Music Manager"
echo "  Your AI music manager. Never sleeps. Doesn't take 20%."
echo ""

# Check Node.js
if ! command -v node &>/dev/null; then
  echo "❌ Node.js is required but not installed."
  echo ""
  echo "Install it from: https://nodejs.org (v20+ recommended)"
  echo "Or with brew:    brew install node"
  exit 1
fi

NODE_VERSION=$(node -v | sed 's/v//' | cut -d. -f1)
if [ "$NODE_VERSION" -lt 20 ]; then
  echo "⚠️  Node.js v20+ recommended. You have $(node -v)."
  echo "   Some features may not work. Continuing anyway..."
  echo ""
fi

# Clone or update
if [ -d "$INSTALL_DIR" ]; then
  echo "📦 Updating existing installation..."
  cd "$INSTALL_DIR"
  git pull --rebase origin main 2>/dev/null || true
else
  echo "📦 Installing Claw Music Manager..."
  git clone --depth 1 "$REPO" "$INSTALL_DIR"
  cd "$INSTALL_DIR"
fi

# Install dependencies
echo "📦 Installing dependencies..."
npm install --omit=dev --silent 2>/dev/null

# Set up state directory
mkdir -p "$STATE_DIR"/{workspace,memory,sessions,agents}

# Copy workspace files if first install
if [ ! -f "$STATE_DIR/workspace/SOUL.md" ]; then
  echo "📁 Setting up workspace..."
  cp -n workspace/SOUL.md "$STATE_DIR/workspace/" 2>/dev/null || true
  cp -n workspace/AGENTS.md "$STATE_DIR/workspace/" 2>/dev/null || true
  cp -n workspace/TOOLS.md "$STATE_DIR/workspace/" 2>/dev/null || true
  cp -n workspace/USER.md "$STATE_DIR/workspace/" 2>/dev/null || true
  cp -rn workspace/*.md "$STATE_DIR/workspace/" 2>/dev/null || true
fi

# Copy config if first install
if [ ! -f "$STATE_DIR/openclaw.json" ]; then
  cp openclaw.json "$STATE_DIR/openclaw.json"
fi

# Create .env template if missing
if [ ! -f "$INSTALL_DIR/.env" ]; then
  cat > "$INSTALL_DIR/.env" << 'ENVEOF'
# Claw Music Manager — Environment Configuration
# Fill in at least one AI model provider

# AI Model (pick one)
ANTHROPIC_API_KEY=
# OPENROUTER_API_KEY=
# GEMINI_API_KEY=

# Slack (optional — run: openclaw channels connect slack)
# SLACK_BOT_TOKEN=
# SLACK_APP_TOKEN=

# State directory
OPENCLAW_STATE_DIR=$HOME/.claw-music-data
OPENCLAW_HOME=$HOME/.claw-music-data
OPENCLAW_CONFIG_PATH=$HOME/.claw-music-data/openclaw.json

# Optional integrations
# SPOTIFY_CLIENT_ID=
# SPOTIFY_CLIENT_SECRET=
# KLAVIYO_API_KEY=
# SHOPIFY_STORE_URL=
# SHOPIFY_ACCESS_TOKEN=
ENVEOF
  echo ""
  echo "📝 Created .env file. Add your API key to get started:"
  echo "   nano $INSTALL_DIR/.env"
fi

# Create start script
cat > "$INSTALL_DIR/start.sh" << 'STARTEOF'
#!/bin/bash
set -a
source "$(dirname "$0")/.env"
set +a
export PATH="$HOME/.local/bin:/opt/homebrew/bin:$PATH"
exec node "$(dirname "$0")/openclaw.mjs" gateway run --port 18789 --allow-unconfigured
STARTEOF
chmod +x "$INSTALL_DIR/start.sh"

# Create PM2 ecosystem file
cat > "$INSTALL_DIR/ecosystem.config.cjs" << 'PM2EOF'
module.exports = {
  apps: [{
    name: "claw-music-manager",
    script: "start.sh",
    interpreter: "/bin/bash",
    cwd: __dirname,
    exp_backoff_restart_delay: 5000,
    max_restarts: 20,
    restart_delay: 3000
  }]
}
PM2EOF

echo ""
echo "  ✅  Claw Music Manager installed!"
echo ""
echo "  Next steps:"
echo ""
echo "  1. Add your AI API key:"
echo "     nano $INSTALL_DIR/.env"
echo ""
echo "  2. Start the manager:"
echo "     cd $INSTALL_DIR && bash start.sh"
echo ""
echo "  3. Connect Slack (optional):"
echo "     cd $INSTALL_DIR && node openclaw.mjs channels connect slack"
echo ""
echo "  4. Or use PM2 for always-on:"
echo "     npm install -g pm2"
echo "     cd $INSTALL_DIR && pm2 start ecosystem.config.cjs"
echo "     pm2 save && pm2 startup"
echo ""
echo "  Your manager will walk you through setup on first message. 🎵"
echo ""
