#!/usr/bin/env bash

# Stop if a command fails
set -euo pipefail

# Move to the project root
cd "$(dirname "$0")/../.."

# Create the SBOM directory
mkdir -p security/sbom

# Generate an SBOM for a Docker image
generate_sbom() {
    NAME="$1"
    IMAGE="$2"

    echo "Generating SBOM for $NAME"

    # Export the local image for Syft to examine
    docker save "$IMAGE" | docker run --rm -i \
        anchore/syft:latest \
        scan docker-archive:/dev/stdin \
        -o spdx-json \
        > "security/sbom/$NAME.spdx.json"

    # Display the number of packages discovered
    jq '.packages | length' \
        "security/sbom/$NAME.spdx.json"
}

# Generate inventories for all four images
generate_sbom frontend frontend:1.0
generate_sbom python-api python-api:2.0
generate_sbom node-api node-api:2.0
generate_sbom java-api java-api:2.0

echo "All SBOMs generated successfully"