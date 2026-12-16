#!/usr/bin/env bash

# Stop the script if a command fails.
set -euo pipefail

# Create a directory for security reports.
mkdir -p security/reports/dependency-check

# Scan application dependencies.
# Fail if a detected vulnerability has CVSS 7 or above.

docker run --rm \
  -v "$PWD:/src:ro" \
  -v "$PWD/security/reports/dependency-check:/report" \
  -v dependency-check-data:/usr/share/dependency-check/data \
  owasp/dependency-check:latest \
  --project "DevOps Lab" \
  --scan /src/frontend \
  --scan /src/services \
  --format HTML \
  --format JSON \
  --out /report \
  --failOnCVSS 7 \
  --nvdApiKey "$NVD_API_KEY"