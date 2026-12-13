#!/usr/bin/env bash
# Checks that the generated files agree with their sources:
#   - contract/openapi.yaml is a valid OpenAPI document;
#   - app/jaspr/test/fixtures/*.json match what the stub answers now
#     (stub/tools/export_fixtures.py --check);
#   - app/jaspr/lib/src/theme/tokens.g.dart matches design/tokens/tokens.json
#     (scripts/generate_tokens.py --check);
#   - the AI agent files in .claude/ are valid (scripts/check_agent_files.py).
# Only checks: it never changes tracked files.
#
# Usage: bash scripts/check_contract.sh
# Exit code: 0 all up to date, 1 something is invalid or stale (the message
# names the command that regenerates it).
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

run uv run --project stub openapi-spec-validator contract/openapi.yaml
run uv run --directory stub python tools/export_fixtures.py --check
run python3 scripts/generate_tokens.py --check
run python3 scripts/check_agent_files.py

if [ "$errors" -gt 0 ]; then
  echo "check_contract: $errors check(s) failed" >&2
  exit 1
fi
echo "check_contract: all checks passed"
