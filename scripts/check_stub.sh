#!/usr/bin/env bash
# Checks the stub gateway in stub/ and the end-to-end test code in e2e/:
# ruff lint and format, then the stub's tests (including the schemathesis
# run against contract/openapi.yaml).
# Only checks: it never changes tracked files (uv creates the git-ignored .venv).
#
# Usage: bash scripts/check_stub.sh
# Exit code: 0 all checks passed, 1 a check failed.
#
# Used by .githooks/pre-commit and the `stub` job of .github/workflows/ci.yml.

set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

errors=0
run() {
  echo "► $*"
  if ! "$@"; then
    echo "  ✗ failed: $*" >&2
    errors=$((errors + 1))
  fi
}

run uv sync --locked --project stub
run uv run --project stub ruff check stub
run uv run --project stub ruff format --check stub
run uv run --directory stub pytest

run uv sync --locked --project e2e
run uv run --project e2e ruff check e2e
run uv run --project e2e ruff format --check e2e

if [ "$errors" -gt 0 ]; then
  echo "check_stub: $errors check(s) failed" >&2
  exit 1
fi
echo "check_stub: all checks passed"
