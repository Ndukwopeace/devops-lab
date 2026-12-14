from fastapi.testclient import TestClient
from main import app

client = TestClient(app)


def test_health():
    response = client.get("/health")

    # Intentionally incorrect status code
    # This test must fail
    assert response.status_code == 500