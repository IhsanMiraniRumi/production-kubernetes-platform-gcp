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



# Task 4: Private Database Connectivity

The backend connects to a **Google Cloud SQL (PostgreSQL 17)** instance using **private networking only**. The database is deployed without a public IP address and is accessible only from resources within the project's VPC.

### Architecture

- **Google Kubernetes Engine (GKE)** hosts the backend application.
- **Cloud SQL (PostgreSQL 17)** is configured with **Private IP** (`ipv4_enabled = false`).
- **Private Service Access (VPC Peering)** connects the VPC to Cloud SQL using a reserved internal IP range.
- Backend pods communicate with Cloud SQL through the VPC's internal network.

### Private Network Design

- Cloud SQL is attached to the project's **private VPC**.
- A **Private Service Networking** connection is established between the VPC and Cloud SQL.
- Since no public IP is assigned, the database cannot be accessed directly from the Internet.

### Network Security

- Cloud SQL accepts connections only through its **private IP** within the VPC.
- The backend runs inside the same VPC, allowing secure internal communication.
- External clients cannot reach the database because public access is disabled.

### Database Credentials

Database credentials are stored securely as **Kubernetes Secrets** and injected into the backend pods as environment variables. Sensitive credentials are never hardcoded in the application source code.

### Verifying Private Access

The database is confirmed to be private by:

- `ipv4_enabled = false` in the Cloud SQL configuration.
- Only a **private IP address** is assigned to the Cloud SQL instance.
- Successful connections are possible only from resources inside the VPC (e.g., GKE or Bastion VM).
- Attempts to connect from the public Internet are rejected.

---

# Task 5: Terraform Cluster Provisioning

The infrastructure is provisioned using **Terraform** with a **module-based architecture**. Each infrastructure component is implemented as a custom Terraform module to improve reusability, maintainability, and separation of concerns.

### Project Structure

```text
terraform/
├── provider.tf
├── main.tf
├── variables.tf
├── outputs.tf
├── backend.tf
├── README.md
└── modules/
    ├── apis/
    ├── network/
    ├── gke/
    ├── cloudsql/
    ├── artifacts-registry/
    ├── cloud-nat/
    ├── iam/
    ├── bastion/
    └── build/
```

### Infrastructure Provisioned

* **Custom VPC** with private subnet, pod, and service CIDR ranges.
* **Private GKE Cluster** with configurable node pools and autoscaling.
* **Google Artifact Registry** for frontend and backend Docker images.
* **Cloud SQL (PostgreSQL)** with private IP connectivity.
* **Cloud NAT** for outbound Internet access from private resources.
* **IAM Service Accounts** for GKE, build server, and bastion host.
* **Bastion** and **Build** virtual machines for cluster administration and CI/CD.

### Configuration

Terraform uses variables to configure:

* Environment
* Region
* Cluster name
* Node machine type
* Node count

Outputs include:

* Cluster name
* Cluster endpoint
* Artifact Registry repositories

### State Management

Terraform is configured to use a **remote backend** for centralized state management. Remote state with locking prevents concurrent modifications and ensures consistency across team members.

### Infrastructure Maintenance

* **Cluster upgrades** are performed by updating the Kubernetes version and applying Terraform changes.
* **Node pools** can be resized or expanded by modifying the node pool configuration.
* **Rolling updates** and autoscaling help minimize downtime during infrastructure changes.
* Separate **development**, **staging**, and **production** environments can be maintained using different Terraform variable files or workspaces.
* Sensitive values such as database passwords are provided through **environment variables or secret management services**, rather than being hardcoded in Terraform.
* Before applying changes, `terraform plan` should always be reviewed carefully. If Terraform proposes recreating the cluster unexpectedly, verify recent configuration changes, imported resources, state consistency, and lifecycle settings before proceeding.

> Note: Only backend.tf.example and terraform.tfvars.example are committed to the repository. Create backend.tf and terraform.tfvars from these examples and provide environment-specific values before running terraform init and terraform apply. Sensitive values (such as database passwords and SSH keys) should never be committed to source control.

