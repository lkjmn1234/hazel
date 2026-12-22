# syntax=docker/dockerfile:1.7
#
# Hazel — production Docker image (Flutter Web + nginx).
#
# Stage 1 compiles the Flutter web app on the *build* host's native platform
# (output is platform-independent JS/Wasm), so multi-arch builds stay fast.
# Stage 2 serves the static bundle with a tiny nginx image for amd64 / arm64
# EC2 instances (t3/t3a/m5 or Graviton t4g/m7g).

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
      ca-certificates curl git unzip xz-utils zip \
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
 && flutter build web --release --no-web-resources-cdn

############################
# Stage 2 — nginx static server
############################
FROM nginx:1.27-alpine AS runtime

LABEL org.opencontainers.image.title="Hazel" \
      org.opencontainers.image.description="Hazel offline-first scheduling app (Flutter Web) served by nginx" \
      org.opencontainers.image.source="https://github.com/lkjmn1234/hazel"

COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/build/web /usr/share/nginx/html

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/healthz || exit 1
