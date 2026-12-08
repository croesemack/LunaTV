#!/bin/sh
set -eu
TAG="${1:-latest}"
OWNER="$(printf '%s' "${GITHUB_REPOSITORY_OWNER}" | tr '[:upper:]' '[:lower:]')"
IMAGE="ghcr.io/${OWNER}/lunatv"

echo "${GITHUB_TOKEN}" | docker login ghcr.io -u "${GITHUB_ACTOR}" --password-stdin
docker buildx create --name ltvbuilder --use || docker buildx use ltvbuilder
docker buildx inspect --bootstrap

docker buildx build \
  --file ./Dockerfile \
  --platform linux/amd64 \
  --tag "${IMAGE}:${TAG}" \
  --provenance=false \
  --sbom=false \
  --push \
  .

echo "pushed ${IMAGE}:${TAG}"
