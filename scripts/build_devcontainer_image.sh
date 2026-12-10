#!/usr/bin/env bash
# Builds the Dev Container toolchain image from .devcontainer/Dockerfile as
# `qi_jaspr_devcontainer:test` and checks that the expected tools are inside it.
# Changes no repository files; it only creates a local Docker image.
#
# Usage: bash scripts/build_devcontainer_image.sh
# Exit code: 0 image built and tools found, non-zero otherwise.
#
# Used by .github/workflows/publish-devcontainer.yml; publish the image with
# scripts/publish_devcontainer_image.sh.

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"

docker build --file .devcontainer/Dockerfile --tag qi_jaspr_devcontainer:test .
docker run --rm qi_jaspr_devcontainer:test bash -lc '
  dart --version &&
  dart --version 2>&1 | grep -q "3.13.4" &&
  jaspr --version | grep -q "0.23.5" &&
  uv --version &&
  uv run --no-project python --version | grep -q "3.12" &&
  "$CHROME_EXECUTABLE" --version
'
