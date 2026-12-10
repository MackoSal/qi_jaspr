#!/usr/bin/env bash
# Builds and starts the whole stack (proxy + site + stub, profile `full` of
# deploy/docker-compose.yml), runs the Playwright tests in e2e/ against it, and
# stops it again. Only checks: it never changes tracked files.
#
# Usage: bash scripts/check_e2e.sh [--keep]
#   --keep  leave the stack running afterwards (http://localhost:8080)
# Needs Docker with Compose, and uv. Installs the Playwright browser on first
# use (with system packages when CI=true).
# Exit code: 0 all tests passed, 1 the stack did not start or a test failed.
#
# Used by the `e2e` job of .github/workflows/ci.yml.

set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

keep=0
[ "${1:-}" = "--keep" ] && keep=1
compose=(docker compose -f deploy/docker-compose.yml --profile full)
base_url="${E2E_BASE_URL:-http://localhost:8080}"

stop_stack() {
  if [ "$keep" -eq 0 ]; then
    "${compose[@]}" down --remove-orphans >/dev/null 2>&1
  fi
}
trap stop_stack EXIT

echo "► starting the stack"
if ! "${compose[@]}" up --build --detach --wait; then
  echo "  ✗ the stack did not start" >&2
  "${compose[@]}" logs --tail 50 >&2
  exit 1
fi
for _ in $(seq 1 60); do
  curl -fsS -o /dev/null "$base_url/pl" && break
  sleep 1
done
if ! curl -fsS -o /dev/null "$base_url/pl"; then
  echo "  ✗ $base_url/pl does not answer" >&2
  "${compose[@]}" logs --tail 50 >&2
  exit 1
fi

echo "► installing the Playwright browser (once)"
install_args=(chromium)
[ "${CI:-}" = "true" ] && install_args=(--with-deps chromium)
uv sync --locked --project e2e || exit 1
uv run --project e2e playwright install "${install_args[@]}" || exit 1

echo "► running the end-to-end tests"
status=0
E2E_BASE_URL="$base_url" uv run --directory e2e pytest || status=1
if [ "$status" -ne 0 ]; then
  "${compose[@]}" logs --tail 50 >&2
  echo "check_e2e: tests failed" >&2
  exit 1
fi
echo "check_e2e: all tests passed"
