# Production-Style Kubernetes Platform Lab

A portfolio project demonstrating a small API delivered through a container and Kubernetes, with GitOps deployment, health checks, metrics, security-conscious defaults, and CI validation.

## Architecture

```text
Developer push / pull request
          |
          v
    GitHub Actions
    |  unit tests
    |  Docker build
    |  secret scan
          |
          v
      Git repository <------ Argo CD
          |                    |
          v                    v
   platform-lab/k8s -----> Kubernetes
                              |
                    Service + 2 API replicas
                              |
                    /healthz /readyz /metrics
                              |
                         Prometheus
```

## Repository layout

- `app/`: FastAPI service, metrics endpoint, and unit tests.
- `Dockerfile`: non-root container image.
- `k8s/`: namespace, Deployment, and ClusterIP Service.
- `argocd/`: declarative Argo CD Application.
- `monitoring/`: Prometheus scrape configuration.
- `loadtest/`: k6 smoke/load test.

## Run locally

From this directory:

```bash
python -m venv .venv
source .venv/bin/activate
pip install -r app/requirements.txt
cd app
pytest -q
uvicorn main:app --reload
```

Open `http://localhost:8000/healthz` and `http://localhost:8000/metrics`.

Build the container:

```bash
docker build -t platform-lab-api:local .
docker run --rm -p 8000:8000 platform-lab-api:local
```

## Kubernetes deployment

1. Build and publish the image to a registry you control.
2. Replace `OWNER` in `k8s/deployment.yaml` with the registry owner and use an immutable image tag.
3. Review resource requests, limits, namespace and cluster policy for your environment.
4. Apply the manifests:

```bash
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl -n platform-lab rollout status deployment/platform-lab-api
```

Do not apply the Argo CD Application until Argo CD is installed and the repository access model is configured. The Application tracks `main`; change `targetRevision` to a release tag or protected environment branch for controlled delivery.

## CI

GitHub Actions runs unit tests, builds the image without publishing it, and scans repository content for accidentally committed secrets. Registry publishing and cluster deployment are intentionally not enabled until registry credentials, deployment identity, and environment-specific approvals are configured.

## Observability and testing

Prometheus can scrape `/metrics` through the Kubernetes Service. The k6 script is a small smoke test; set `BASE_URL` to the service endpoint before running it.

## Security notes

- The container runs as a non-root user.
- Kubernetes applies non-root, read-only filesystem, dropped capabilities and resource limits.
- No credentials or kubeconfig files belong in this repository.
- Use workload identity or short-lived credentials for any future registry or cluster integration.
- Review third-party GitHub Actions and pin them to full commit SHAs before using this in a hardened production pipeline.

## Scope

This is a demonstration lab, not a production-ready platform. It does not create cloud infrastructure, publish images, install Argo CD/Prometheus, or deploy to a live cluster automatically.
