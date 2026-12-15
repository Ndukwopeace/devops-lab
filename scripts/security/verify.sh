#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/../.."

source scripts/security/images.sh

mkdir -p security/verification

# Verify every application image
for NAME in "${COMPONENTS[@]}"; do

    IMAGE="$REGISTRY/$NAME:$TAG"

    echo "Verifying $NAME"

    docker run --rm \
        -v "$PWD:/work" \
        -w /work \
        ghcr.io/sigstore/cosign/cosign:latest \
        verify --key cosign.pub "$IMAGE" \
        > "security/verification/$NAME.json"

done

echo "All signatures verified successfully"