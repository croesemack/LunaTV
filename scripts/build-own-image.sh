#!/bin/sh
set -eu
TAG="${1:-latest}"
OWNER="$(printf '%s' "${GITHUB_REPOSITORY_OWNER}" | tr '[:upper:]' '[:lower:]')"
IMAGE="ghcr.io/${OWNER}/lunatv:${TAG}"
echo "${GITHUB_TOKEN}" | docker login ghcr.io -u "${GITHUB_ACTOR}" --password-stdin
docker buildx create --name ltvbuilder --use >/dev/null
docker buildx inspect --bootstrap >/dev/null
docker buildx build --file ./Dockerfile --platform linux/amd64 --provenance=false --sbom=false --push --tag "${IMAGE}" .
echo "pushed ${IMAGE}"
