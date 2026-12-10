#!/usr/bin/env bash
# Runs the site with hot reload (`jaspr serve` on port 8081) for local
# development. Start the stub and the proxy first:
#   docker compose -f deploy/docker-compose.yml --profile dev up --build
# Then open http://localhost:8080 (the proxy sends /api/* to the stub and
# everything else here). Changes no files except the git-ignored build output.
#
# Usage: bash scripts/dev_web.sh
# Overrides: GATEWAY_URL (default http://localhost:8000),
#            PUBLIC_BASE_URL (default http://localhost:8080).
# Exit code: that of `jaspr serve`.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root/app/jaspr"

export GATEWAY_URL="${GATEWAY_URL:-http://localhost:8000}"
export PUBLIC_BASE_URL="${PUBLIC_BASE_URL:-http://localhost:8080}"
export PATH="$PATH:$HOME/.pub-cache/bin"

if ! command -v jaspr >/dev/null 2>&1; then
  echo "jaspr CLI not found. Install it: dart pub global activate jaspr_cli 0.23.5" >&2
  exit 1
fi
exec jaspr serve --port 8081
