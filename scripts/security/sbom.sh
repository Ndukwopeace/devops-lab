#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/../.."

mkdir -p security/sbom

# Create a temporary directory inside the project
TEMP_DIR=$(mktemp -d "$PWD/.sbom-temp.XXXXXX")

# Automatically remove temporary files
trap 'rm -rf "$TEMP_DIR"' EXIT

generate_sbom() {
    NAME="$1"
    IMAGE="$2"

    echo "Generating SBOM for $NAME"

    # Export the Docker image
    docker save -o "$TEMP_DIR/image.tar" "$IMAGE"

    # Generate the SBOM using Syft
    docker run --rm \
        -v "$TEMP_DIR:/input:ro" \
        anchore/syft:latest \
        scan docker-archive:/input/image.tar \
        -o spdx-json \
        > "$TEMP_DIR/report.json"

    # Check that the JSON report is valid
    jq -e '.packages | type == "array"' \
        "$TEMP_DIR/report.json" > /dev/null

    # Save the validated report
    mv "$TEMP_DIR/report.json" \
        "security/sbom/$NAME.spdx.json"

    echo "Packages discovered:"
    jq '.packages | length' \
        "security/sbom/$NAME.spdx.json"

    rm "$TEMP_DIR/image.tar"
}

generate_sbom frontend frontend:1.0
generate_sbom python-api python-api:2.0
generate_sbom node-api node-api:2.0
generate_sbom java-api java-api:2.0

echo "All SBOMs generated successfully"