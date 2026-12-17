#!/usr/bin/env bash

# Stop if a command fails
set -euo pipefail

# Create the report directory
mkdir -p security/reports/dependency-check

# Allow the scanner container to write reports
chmod 777 security/reports/dependency-check

# Scan application dependencies
docker run --rm \
  -v "$PWD:/src:ro" \
  -v "$PWD/security/reports/dependency-check:/report" \
  -v dependency-check-data:/usr/share/dependency-check/data \
  owasp/dependency-check:latest \
  --project "DevOps Lab" \
  --scan /src/frontend \
  --scan /src/services \
  --format JSON \
  --format HTML \
  --out /report \
  --log /report/dependency-check.log \
  --failOnCVSS 7 \
  --nvdApiKey "$NVD_API_KEY"