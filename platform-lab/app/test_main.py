from fastapi.testclient import TestClient
from main import app

client = TestClient(app)

def test_root():
    response = client.get("/")
    assert response.status_code == 200
    assert response.json()["status"] == "ok"

def test_health_and_readiness():
    assert client.get("/healthz").json() == {"status": "healthy"}
    assert client.get("/readyz").json() == {"status": "ready"}

def test_metrics_endpoint():
    response = client.get("/metrics")
    assert response.status_code == 200
    assert "http_requests_total" in response.text

def test_metrics_use_route_template_not_raw_path():
    # Arbitrary unmatched paths must collapse into one "unmatched" label
    # instead of creating a new Prometheus series per raw URL.
    assert client.get("/no-such-route-abc123").status_code == 404
    assert client.get("/another-missing-path-xyz789").status_code == 404
    metrics = client.get("/metrics").text
    assert 'path="unmatched"' in metrics
    assert "no-such-route-abc123" not in metrics
    assert "another-missing-path-xyz789" not in metrics

def test_metrics_label_known_routes():
    client.get("/healthz")
    metrics = client.get("/metrics").text
    assert 'path="/healthz"' in metrics
