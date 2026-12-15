#!/usr/bin/env bash

# Container registry
REGISTRY="ghcr.io/ndukwopeace/devops-lab"

# Release commit (override if needed)
TAG="${RELEASE_TAG:-$(git rev-parse HEAD)}"

# Our four applications
COMPONENTS=(frontend python-api node-api java-api)