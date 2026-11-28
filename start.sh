#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
if find workspace -type f \( -name '.env' -o -name '*.env' -o -name '*.pem' -o -name '*.key' \) -print -quit | grep -q .; then
  echo 'Refusing to mount workspace containing likely secret files.' >&2
  exit 1
fi
docker compose up -d --build hunter-sandbox
echo 'Enter with: docker compose exec hunter-sandbox bash'
