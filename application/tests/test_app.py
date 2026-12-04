from fastapi.testclient import TestClient
from application.app.main import app

client = TestClient(app)

def test_endpoints():
    for path in ("/", "/healthz", "/readyz", "/version"):
        assert client.get(path).status_code == 200
    assert client.get("/healthz").json()["status"] == "ok"
