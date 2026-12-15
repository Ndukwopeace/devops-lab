#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/../.."

source scripts/security/images.sh

# Ask for the private key password
read -rs -p "Cosign password: " COSIGN_PASSWORD
echo
export COSIGN_PASSWORD

# Sign each published image
for NAME in "${COMPONENTS[@]}"; do

    IMAGE="$REGISTRY/$NAME:$TAG"

    # Resolve the immutable image digest
    DIGEST=$(docker buildx imagetools inspect "$IMAGE" \
        --format '{{json .Manifest.Digest}}' | jq -r .)

    echo "Signing $NAME"

    docker run --rm \
        -v "$PWD:/work" \
        -v "$HOME/.docker:/root/.docker:ro" \
        -w /work \
        -e COSIGN_PASSWORD \
        ghcr.io/sigstore/cosign/cosign:latest \
        sign --yes --key cosign.key \
        "$REGISTRY/$NAME@$DIGEST"

done

unset COSIGN_PASSWORD