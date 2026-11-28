#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if command -v docker >/dev/null 2>&1 && docker compose version >/dev/null 2>&1; then
  exec docker compose -f compose.yaml "$@"
fi
if command -v docker-compose >/dev/null 2>&1; then
  exec docker-compose -f compose.yaml "$@"
fi

cat >&2 <<'EOF'
Docker Compose is missing. Install Docker Compose v2, then check:
  docker compose version

Docker Desktop includes Compose. On supported Linux distributions, install
the docker-compose-plugin package. This project also accepts a standalone
docker-compose executable if it is already installed.
EOF
exit 1
