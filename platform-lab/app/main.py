from fastapi import FastAPI, Response
from prometheus_client import CONTENT_TYPE_LATEST, Counter, generate_latest

app = FastAPI(title="Platform Lab API", version="1.0.0")
REQUESTS = Counter("http_requests_total", "Total HTTP requests", ["path"])

@app.middleware("http")
async def count_requests(request, call_next):
    response = await call_next(request)
    # Label by the matched route template (e.g. "/healthz"), never the raw
    # URL path: arbitrary 404 paths would otherwise create unbounded
    # Prometheus label cardinality. Unmatched requests share one label.
    route = request.scope.get("route")
    path_label = getattr(route, "path", None) or "unmatched"
    REQUESTS.labels(path=path_label).inc()
    return response

@app.get("/")
def root():
    return {"service": "platform-lab-api", "status": "ok"}

@app.get("/healthz")
def health():
    return {"status": "healthy"}

@app.get("/readyz")
def ready():
    return {"status": "ready"}

@app.get("/metrics")
def metrics():
    return Response(generate_latest(), media_type=CONTENT_TYPE_LATEST)
