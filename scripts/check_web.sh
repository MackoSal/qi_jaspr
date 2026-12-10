#!/usr/bin/env bash
# Checks the Jaspr site in app/jaspr: formatting, static analysis, and tests
# (VM tests, then browser tests in test/browser/ with headless Chrome).
# Only checks: it never changes tracked files. It does write the git-ignored
# `lib/*.options.dart` that jaspr_builder generates, because the analyzer and
# the tests need them.
#
# Usage: bash scripts/check_web.sh
# Chrome: uses $CHROME_EXECUTABLE, else google-chrome / chromium on PATH. When
# none is found the browser tests are skipped with a warning; in CI (CI=true)
# a missing browser is an error.
# Exit code: 0 all checks passed, 1 a check failed.
#
# Used by .githooks/pre-commit and the `web` job of .github/workflows/ci.yml.

set -uo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root/app/jaspr"

errors=0
run() {
  echo "► $*"
  if ! "$@"; then
    echo "  ✗ failed: $*" >&2
    errors=$((errors + 1))
  fi
}

run dart pub get --enforce-lockfile
run dart run build_runner build --delete-conflicting-outputs
run dart format --output=none --set-exit-if-changed lib test
run dart analyze --fatal-infos
run dart test

chrome="${CHROME_EXECUTABLE:-}"
if [ -z "$chrome" ]; then
  for candidate in google-chrome google-chrome-stable chromium chromium-browser; do
    if command -v "$candidate" >/dev/null 2>&1; then
      chrome="$(command -v "$candidate")"
      break
    fi
  done
fi
if [ -n "$chrome" ]; then
  run env CHROME_EXECUTABLE="$chrome" dart test -p chrome test/browser
elif [ "${CI:-}" = "true" ]; then
  echo "  ✗ no Chrome found for the browser tests (set CHROME_EXECUTABLE)" >&2
  errors=$((errors + 1))
else
  echo "  ! browser tests skipped: no Chrome found (set CHROME_EXECUTABLE)" >&2
fi

if [ "$errors" -gt 0 ]; then
  echo "check_web: $errors check(s) failed" >&2
  exit 1
fi
echo "check_web: all checks passed"
