# Toolchain image of qi_jaspr, shared by the Dev Container and CI.
# Keep tool versions in sync with docs/DEVELOPMENT_CONTAINER.md,
# deploy/Dockerfile.web (Dart SDK, Jaspr CLI), and deploy/Dockerfile.stub (uv).
FROM ubuntu:24.04

ARG DART_VERSION=3.13.4
ARG JASPR_CLI_VERSION=0.23.5
ARG UV_VERSION=0.11.6

ENV DEBIAN_FRONTEND=noninteractive \
    DART_HOME=/opt/dart-sdk \
    PUB_CACHE=/home/ubuntu/.pub-cache \
    UV_PYTHON_DOWNLOADS=automatic \
    CHROME_EXECUTABLE=/usr/bin/google-chrome
ENV PATH="${DART_HOME}/bin:${PUB_CACHE}/bin:/home/ubuntu/.local/bin:${PATH}"

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git unzip xz-utils python3 python3-venv wget gnupg \
 && rm -rf /var/lib/apt/lists/*

# Google Chrome for `dart test -p chrome` (browser tests of the @client islands).
RUN wget -q -O /tmp/chrome.deb https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb \
 && apt-get update \
 && apt-get install -y --no-install-recommends /tmp/chrome.deb \
 && rm -rf /tmp/chrome.deb /var/lib/apt/lists/*

# Dart SDK, pinned (jaspr_builder 0.23.5 does not resolve on Dart 3.14).
RUN curl -fsSL -o /tmp/dart.zip \
      "https://storage.googleapis.com/dart-archive/channels/stable/release/${DART_VERSION}/sdk/dartsdk-linux-x64-release.zip" \
 && unzip -q /tmp/dart.zip -d /opt \
 && rm /tmp/dart.zip

# uv (Python projects in stub/ and e2e/).
COPY --from=ghcr.io/astral-sh/uv:0.11.6 /uv /uvx /usr/local/bin/

USER ubuntu
RUN dart pub global activate jaspr_cli ${JASPR_CLI_VERSION} \
 && uv python install 3.12

WORKDIR /workspace
LABEL org.opencontainers.image.title="qi_jaspr toolchain" \
      org.opencontainers.image.description="Dart, Jaspr CLI, uv/Python, and Chrome for the qi_jaspr template"
