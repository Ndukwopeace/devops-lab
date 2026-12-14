#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/../.."

export DB_NAME=integrationdb
export DB_USER=integrationuser
export DB_PASSWORD=integrationpassword
export MYSQL_ROOT_PASSWORD=integrationrootpassword

PROJECT="devops-integration-$$"

compose() {
    docker compose -p "$PROJECT" "$@"
}

cleanup() {
    compose down -v --remove-orphans
}

trap cleanup EXIT

echo "Starting isolated test databases..."

compose up -d --wait --wait-timeout 180 postgres mysql

echo "Testing Python API and PostgreSQL..."

compose run --rm --no-deps python-api python -c '
from database import get_connection

with get_connection() as conn:
    with conn.cursor() as cursor:
        cursor.execute("SELECT 1")
        assert cursor.fetchone()[0] == 1

from main import app
from fastapi.testclient import TestClient

response = TestClient(app).get("/ready")
assert response.status_code == 200
assert response.json()["status"] == "ready"

print("PASS: Python PostgreSQL integration")
'

echo "Testing Node.js API and PostgreSQL..."

compose run --rm --no-deps node-api node -e '
const assert = require("node:assert/strict");
const pool = require("./database");
const app = require("./app");

(async () => {
    const result = await pool.query("SELECT 1 AS value");
    assert.equal(result.rows[0].value, 1);

    const server = app.listen(0, "127.0.0.1");

    try {
        const port = server.address()?.port ??
            await new Promise(resolve =>
                server.once("listening", () =>
                    resolve(server.address().port)));

        const response = await fetch(
            `http://127.0.0.1:${port}/ready`
        );

        assert.equal(response.status, 200);
        assert.equal((await response.json()).status, "ready");

        console.log("PASS: Node.js PostgreSQL integration");
    } finally {
        server.close();
    }
})().catch(error => {
    console.error(error);
    process.exitCode = 1;
}).finally(() => pool.end());
'

echo "Testing Java API and MySQL..."

compose run -d --no-deps --name "$PROJECT-java" java-api

compose run --rm --no-deps \
    -e TEST_JAVA_HOST="$PROJECT-java" \
    python-api python -c '
import os
import time
import json
import urllib.request

url = "http://" + os.environ["TEST_JAVA_HOST"] + ":8080/ready"

for attempt in range(60):
    try:
        with urllib.request.urlopen(url, timeout=5) as response:
            assert response.status == 200
            assert json.load(response)["status"] == "ready"
        print("PASS: Java MySQL integration")
        break
    except Exception:
        time.sleep(2)
else:
    raise RuntimeError("Java database readiness failed")
'

echo "ALL INTEGRATION TESTS PASSED"
