#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/openclaw" && pwd)"
cd "$ROOT"

: "${OPENCLAW_GATEWAY_TOKEN:=playground-change-me}"

mkdir -p /home/lee/.openclaw/workspace/openclaw-playground/state/config
mkdir -p /home/lee/.openclaw/workspace/openclaw-playground/state/workspace

cat > .env <<EOF
OPENCLAW_IMAGE=openclaw:playground
OPENCLAW_CONFIG_DIR=/home/lee/.openclaw/workspace/openclaw-playground/state/config
OPENCLAW_WORKSPACE_DIR=/home/lee/.openclaw/workspace/openclaw-playground/state/workspace
OPENCLAW_GATEWAY_PORT=28789
OPENCLAW_BRIDGE_PORT=28790
OPENCLAW_GATEWAY_BIND=lan
OPENCLAW_GATEWAY_TOKEN=${OPENCLAW_GATEWAY_TOKEN}
EOF

docker build -t openclaw:playground -f Dockerfile .
docker compose -f docker-compose.yml -f docker-compose.playground.yml up -d openclaw-gateway

echo "[OK] playground gateway up: http://127.0.0.1:28789"

auth_cmd=(docker compose -f docker-compose.yml -f docker-compose.playground.yml run --rm openclaw-cli)

if [[ -n "${DISCORD_BOT_TOKEN:-}" ]]; then
  "${auth_cmd[@]}" config set channels.discord.token "\"${DISCORD_BOT_TOKEN}\"" --json
  "${auth_cmd[@]}" config set channels.discord.enabled true --json
  "${auth_cmd[@]}" gateway restart || true
  echo "[OK] discord token configured"
else
  echo "[INFO] DISCORD_BOT_TOKEN not set; skipped discord config"
fi

echo "Next: run onboard if needed"
echo "  docker compose -f docker-compose.yml -f docker-compose.playground.yml run --rm openclaw-cli onboard"
