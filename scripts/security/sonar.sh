#!/usr/bin/env bash

# Stop if any command fails
set -euo pipefail

# Require an authentication token
: "${SONAR_TOKEN:?SONAR_TOKEN is required}"

# Discover the existing SonarQube network
NETWORK=$(docker inspect clo2-sonarqube-sonarqube-1 \
  --format '{{range $key, $value := .NetworkSettings.Networks}}{{$key}}{{end}}')

# Execute source code analysis
docker run --rm \
  --network "$NETWORK" \
  -e SONAR_TOKEN \
  -e SONAR_HOST_URL=http://clo2-sonarqube-sonarqube-1:9000 \
  -v "$PWD:/usr/src" \
  sonarsource/sonar-scanner-cli:11.4