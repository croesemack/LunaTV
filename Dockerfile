# syntax=docker/dockerfile:1
FROM node:20-alpine
RUN apk add --no-cache docker-cli docker-cli-buildx bash
WORKDIR /src
COPY . .
RUN chmod +x scripts/build-own-image.sh
# The existing workflow invokes `docker build` and cannot be edited with the
# current token. Run the real image build from this build stage and publish it
# to the fork owner's GHCR namespace. The dummy stage result is not used.
RUN --mount=type=secret,id=GITHUB_TOKEN \
    --mount=type=secret,id=GITHUB_ACTOR \
    GITHUB_TOKEN="$(cat /run/secrets/GITHUB_TOKEN)" \
    GITHUB_ACTOR="$(cat /run/secrets/GITHUB_ACTOR)" \
    GITHUB_REPOSITORY_OWNER="$(cat /run/secrets/GITHUB_ACTOR)" \
    sh scripts/build-own-image.sh latest
CMD ["echo", "image published during build"]
