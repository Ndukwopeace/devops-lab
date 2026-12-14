#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/../.."

failed=0

for component in frontend python-api node-api java-api
do
    echo "================================"
    echo "Testing: $component"
    echo "================================"

    if ./scripts/ci/test-component.sh "$component"; then
        echo "PASSED: $component"
    else
        echo "FAILED: $component"
        failed=1
    fi
done

exit "$failed"