# syntax=docker/dockerfile:1.7
#
# Hazel — production Docker image (Flutter Web Wasm/Skwasm + JS fallback + nginx).
#
# Stage 1 compiles the Flutter web app with `--wasm` (Skwasm + WasmGC for fast
# load and runtime, with automatic JS/CanvasKit fallback for older browsers),
# strips unused debug symbols, and pre-compresses all static assets with
# `gzip -9` so nginx serves them with zero runtime CPU overhead.
# Stage 2 serves the static bundle on a tiny nginx image for amd64 / arm64 EC2.

ARG FLUTTER_VERSION=3.50.4

############################
# Stage 1 — Flutter web build
############################
FROM --platform=$BUILDPLATFORM debian:bookworm-slim AS build

ARG FLUTTER_VERSION
ENV FLUTTER_HOME=/opt/flutter \
    PUB_CACHE=/opt/pub-cache \
    CI=true
ENV PATH="${FLUTTER_HOME}/bin:${FLUTTER_HOME}/bin/cache/dart-sdk/bin:${PATH}"

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl git gzip unzip xz-utils zip \
 && rm -rf /var/lib/apt/lists/*

RUN git clone --depth 1 --branch "${FLUTTER_VERSION}" \
      https://github.com/flutter/flutter.git "${FLUTTER_HOME}" \
 && git config --global --add safe.directory "${FLUTTER_HOME}" \
 && flutter config --no-analytics --no-cli-animations \
 && flutter config --enable-web \
 && flutter precache --web \
 && flutter --version

WORKDIR /app

# Resolve dependencies first so this layer is cached between code changes.
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get

COPY . .
RUN flutter gen-l10n \
 && flutter build web --release --wasm --no-web-resources-cdn \
 # Strip browser-unused debug symbol and source map files (~8.5 MB).
 && find build/web -type f \( -name '*.symbols' -o -name '*.map' \) -delete \
 # Pre-compress compressible static assets at max level so EC2 spends 0 CPU gzipping.
 && find build/web -type f \( \
      -name '*.wasm' -o -name '*.js' -o -name '*.mjs' -o -name '*.html' \
      -o -name '*.css' -o -name '*.json' -o -name '*.svg' -o -name '*.ttf' \
      -o -name '*.otf' \
    \) -size +1024c -exec gzip -9 -k {} +

############################
# Stage 2 — nginx static server
############################
FROM nginx:1.27-alpine AS runtime

LABEL org.opencontainers.image.title="Hazel" \
      org.opencontainers.image.description="Hazel offline-first scheduling app (Flutter Web Wasm + nginx)" \
      org.opencontainers.image.source="https://github.com/lkjmn1234/hazel"

# Default to port 80 (EC2), while automatically honoring Render's $PORT (10000).
ENV PORT=80 \
    NGINX_ENVSUBST_FILTER=^PORT$

COPY deploy/nginx.conf /etc/nginx/templates/default.conf.template
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null "http://127.0.0.1:${PORT}/healthz" || exit 1
