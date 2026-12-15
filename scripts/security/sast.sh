#!/usr/bin/env bash

# Stop if a command fails
set -euo pipefail

# Move to the project root
cd "$(dirname "$0")/../.."

# Create the report directory
mkdir -p security/reports

# Scan source code using Semgrep
# --error makes findings fail the security check
# --strict makes scan errors fail the check

docker run --rm \
  -v "$PWD:/src" \
  -w /src \
  semgrep/semgrep:1.188.0 \
  semgrep scan \
  --config p/security-audit \
  --config p/owasp-top-ten \
  --error \
  --strict \
  --json \
  --output security/reports/semgrep-ci.json \
  .