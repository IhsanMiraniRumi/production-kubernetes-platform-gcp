# Task 1: Frontend, Backend, Docker, and Docker Compose

## Prerequisites

* Docker
* Docker Compose

## Steps

Clone the repository:

```bash
git clone <repository-url>

cd <repository-name>
```

Configure the required environment files:

* `.env`
* `backend/.env`
* `backend/config.yml`
* `frontend/.env.local` (if you need to change the default backend URL)

Start all services:

```bash
docker compose up --build -d
```

Run the database migrations inside the backend container:

```bash
docker exec -it backend sh

./backend migration up

exit
```

The applications will be available at:

| Service      | URL                                                                        |
| ------------ | -------------------------------------------------------------------------- |
| Frontend     | [http://localhost:3000](http://localhost:3000)                             |
| Backend API  | [http://localhost:8080](http://localhost:8080)                             |
| Health Check | [http://localhost:8080/health](http://localhost:8080/health) |

To stop the services:

```bash
docker compose down
```

To remove the database volume as well:

```bash
docker compose down -v
```

# Task 2: CI/CD Pipeline

The project uses **GitHub Actions** with **two independent pipelines** to isolate frontend and backend deployments.

| Pipeline | Branch         |
| -------- | -------------- |
| Backend  | `backend-dev`  |
| Frontend | `frontend-dev` |

Each workflow is triggered only when changes are pushed to its respective branch and directory.

---

## Pipeline Workflow

Both pipelines follow the same CI/CD process:

1. Checkout source code
2. Install dependencies
3. Run code validation (`go vet` for backend, `npm run lint` for frontend)
4. Build Docker image
5. Tag image using the GitHub run number
6. Push image to **Google Artifact Registry**
7. Update Kubernetes deployment manifest (GitOps deployment)

---

## Docker Image Tagging

Images are versioned using the GitHub Actions run number.

Example:

```text
backend:15
frontend:15
```

This provides unique and traceable image versions for every deployment.

---

## Deployment

Instead of running `kubectl apply` directly, the pipelines update the Kubernetes deployment manifests with the new image tag and push the changes to the manifests branch, following a **GitOps** deployment approach.

---

## Secrets Management

Sensitive information is stored securely using **GitHub Secrets**. The pipelines authenticate to Google Cloud through **Workload Identity Federation**, eliminating the need for service account keys.

Secrets used include:

* `WIF_PROVIDER`
* `WIF_SERVICE_ACCOUNT`
* `MANIFESTS_DEPLOY_KEY`

---

# Task 3: Kubernetes Manifests

The Kubernetes manifests are organized under the `k8s/` directory and deploy the frontend and backend as separate applications following Kubernetes best practices.

### Directory Structure

```text
k8s/
├── frontend-deployment.yaml
├── frontend-service.yaml
├── frontend-hpa.yaml
├── backend-deployment.yaml
├── backend-service.yaml
├── backend-hpa.yaml
└── backend-secret-example.yaml
```

### Deployment Overview

- **Frontend** and **backend** are deployed as separate `Deployment` resources.
- The **backend** listens on **port 8080** and is exposed internally through a **ClusterIP Service**.
- The **frontend** is exposed externally through an **Ingress**, while communicating with the backend via its internal service.
- Both applications are configured with a **minimum of 2 replicas** (using Horizontal Pod Autoscaler).
- **Readiness** and **Liveness** probes are configured to monitor application health.
- **CPU and memory requests/limits** are defined for efficient resource allocation.
- Backend configuration is managed through a **ConfigMap**, while sensitive database credentials are provided through a **Secret**.
- Docker images use **versioned tags** (e.g., `backend:6`) instead of the `latest` tag to ensure reproducible deployments.

### Secrets Management

A sample secret (`backend-secret-example.yaml`) is included to demonstrate how database credentials should be stored. Actual secret values should be created securely in the target Kubernetes cluster and should never be committed to source control.

