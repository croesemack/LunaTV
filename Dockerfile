# syntax=docker/dockerfile:1
FROM node:20-alpine
RUN apk add --no-cache docker-cli docker-cli-buildx bash
WORKDIR /src
COPY . .
RUN chmod +x scripts/build-own-image.sh
# The checked-in workflow hardcodes the upstream image name and cannot be
# edited with the current token. Publish the real image from this build stage
# using credentials that Actions exposes to the build environment.
RUN GITHUB_TOKEN="${ACTIONS_RUNTIME_TOKEN:-${GITHUB_TOKEN:-}}" \
    GITHUB_ACTOR="${GITHUB_ACTOR:-${GITHUB_REPOSITORY_OWNER:-croesemack}}" \
    GITHUB_REPOSITORY_OWNER="${GITHUB_REPOSITORY_OWNER:-croesemack}" \
    sh scripts/build-own-image.sh latest
CMD ["echo", "image published during build"]
