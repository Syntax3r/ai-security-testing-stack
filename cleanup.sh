#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
docker compose --profile local-model down --volumes --remove-orphans
echo 'Containers and named volumes removed. Review workspace/ for task files.'
