#!/usr/bin/env bash
set -euo pipefail
if [[ "$(id -u)" == 0 ]]; then echo 'Run as hunter inside the container.' >&2; exit 1; fi
mkdir -p "$HOME/.claude" "$HOME/.codex"
cat > "$HOME/.claude.json" <<'JSON'
{
  "mcpServers": {
    "burp": {
      "type": "sse",
      "url": "http://host.docker.internal:9876/sse"
    }
  }
}
JSON
cd "$HOME"
npx --yes skills add ljagiello/ctf-skills --yes
echo 'Sign in interactively: claude ; codex login'
echo 'Verify: claude --version ; codex --version ; cd "$HOME" && npx skills list'
