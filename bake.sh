#!/bin/bash
# Version lives in VERSION (bumped by .githooks/commit-msg), so the image is
# tagged by its own version rather than by the Tor package version.
GIT_SHA=$(git rev-parse HEAD) \
GIT_REF=$(git rev-parse --abbrev-ref HEAD) \
IMAGE_VERSION=$(cat VERSION) \
docker buildx bake -f docker-bake.hcl "$@"
