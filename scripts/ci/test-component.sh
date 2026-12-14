#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/../.."

case "${1:-}" in

    frontend)
    docker run --rm \
        -v "$PWD/frontend":/app \
        -v /app/node_modules \
        -v devops-npm-cache:/root/.npm \
        -w /app \
        node:22-slim \
        sh -c "npm ci --include=dev --prefer-offline --no-audit --no-fund && npm test && npm run build"
    ;;

    python-api)
        docker run --rm \
            -v "$PWD/services/python-api":/app \
            -w /app \
            python:3.13-slim \
            sh -c "pip install -r requirements.txt && python -m pytest -v"
        ;;

    node-api)
    docker run --rm \
        -v "$PWD/services/node-api":/app \
        -v /app/node_modules \
        -v devops-npm-cache:/root/.npm \
        -w /app \
        node:22-slim \
        sh -c "npm ci --prefer-offline --no-audit --no-fund && npm test"
    ;;

    java-api)
        docker run --rm \
            -v "$PWD/services/java-api":/app \
            -v devops-maven-cache:/root/.m2 \
            -w /app \
            maven:3.9-eclipse-temurin-21 \
            sh ./mvnw -B -ntp test
        ;;

    *)
        echo "Unknown component: ${1:-}"
        exit 1
        ;;

esac