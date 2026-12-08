#!/bin/sh
set -eu
TAG="${1:-latest}"
OWNER="$(printf '%s' "${GITHUB_REPOSITORY_OWNER:-${GITHUB_ACTOR:-croesemack}}" | tr '[:upper:]' '[:lower:]')"
IMAGE="ghcr.io/${OWNER}/lunatv:${TAG}"
SRC="${SOURCE_IMAGE:-${1:-}}"

if [ -z "${GITHUB_TOKEN:-}" ]; then
  echo "GITHUB_TOKEN is empty" >&2
  exit 1
fi
if [ -z "${SRC}" ] || [ ! -f "${SRC}" ]; then
  echo "source image archive missing: ${SRC}" >&2
  exit 1
fi

echo "${GITHUB_TOKEN}" | docker login ghcr.io -u "${GITHUB_ACTOR:-${OWNER}}" --password-stdin
docker load -i "${SRC}"
LOADED="$(docker image ls --format '{{.Repository}}:{{.Tag}}' | head -n 1)"
docker tag "${LOADED}" "${IMAGE}"
docker push "${IMAGE}"
echo "pushed ${IMAGE}"
