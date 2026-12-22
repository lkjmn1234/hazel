#!/usr/bin/env bash
# Hazel — one-shot EC2 setup & deploy script.
#
# Supports Amazon Linux 2023 and Ubuntu 22.04/24.04 (x86_64 or arm64/Graviton).
# Re-run any time to pull and redeploy the latest image.
#
# Usage (on the EC2 instance):
#   curl -fsSL https://raw.githubusercontent.com/lkjmn1234/hazel/main/deploy/ec2-setup.sh -o ec2-setup.sh
#   sudo bash ec2-setup.sh
#
# Optional environment variables:
#   IMAGE=ghcr.io/lkjmn1234/hazel:latest   image to deploy
#   HOST_PORT=80                           public port on the instance
#   GHCR_USER / GHCR_TOKEN                 only needed if the GHCR package is private
#                                          (token needs the read:packages scope)
set -euo pipefail

IMAGE="${IMAGE:-ghcr.io/lkjmn1234/hazel:latest}"
HOST_PORT="${HOST_PORT:-80}"
CONTAINER_NAME="hazel"

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root: sudo bash $0" >&2
  exit 1
fi

install_docker() {
  if command -v docker >/dev/null 2>&1; then
    echo "==> Docker already installed: $(docker --version)"
    return
  fi
  . /etc/os-release
  case "${ID}" in
    amzn)
      echo "==> Installing Docker on Amazon Linux"
      dnf install -y docker
      ;;
    ubuntu|debian)
      echo "==> Installing Docker on ${PRETTY_NAME}"
      apt-get update -y
      apt-get install -y docker.io
      ;;
    *)
      echo "Unsupported OS '${ID}'. Install Docker manually and re-run." >&2
      exit 1
      ;;
  esac
  systemctl enable --now docker
  # Allow the default login user to run docker without sudo.
  for u in ec2-user ubuntu admin; do
    id "$u" >/dev/null 2>&1 && usermod -aG docker "$u" || true
  done
}

install_docker
systemctl is-active --quiet docker || systemctl start docker

if [[ -n "${GHCR_USER:-}" && -n "${GHCR_TOKEN:-}" ]]; then
  echo "==> Logging in to ghcr.io as ${GHCR_USER}"
  echo "${GHCR_TOKEN}" | docker login ghcr.io -u "${GHCR_USER}" --password-stdin
fi

echo "==> Pulling ${IMAGE}"
docker pull "${IMAGE}"

echo "==> (Re)starting container '${CONTAINER_NAME}' on port ${HOST_PORT}"
docker rm -f "${CONTAINER_NAME}" >/dev/null 2>&1 || true
docker run -d \
  --name "${CONTAINER_NAME}" \
  --restart unless-stopped \
  -p "${HOST_PORT}:80" \
  "${IMAGE}"

echo "==> Waiting for health check"
for _ in $(seq 1 30); do
  if curl -fsS "http://127.0.0.1:${HOST_PORT}/healthz" >/dev/null 2>&1; then
    PUBLIC_IP="$(curl -fsS -m 2 http://checkip.amazonaws.com 2>/dev/null || echo '<EC2-public-IP>')"
    echo "==> Hazel is live: http://${PUBLIC_IP}:${HOST_PORT}/"
    docker image prune -f >/dev/null 2>&1 || true
    exit 0
  fi
  sleep 1
done

echo "Container did not become healthy. Recent logs:" >&2
docker logs --tail 50 "${CONTAINER_NAME}" >&2
exit 1
