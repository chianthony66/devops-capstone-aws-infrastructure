# Cloud-Native TaskApp Deployment on AWS

**Author:** Anthony Chidi  
**Program:** TS Academy DevOps Engineering 2026  
**GitHub:** https://github.com/chianthony66

---

## Project Summary

This project demonstrates the design, provisioning, and deployment of a production-grade cloud-native infrastructure on AWS. The application is a full-stack Task Management system consisting of a React frontend, Flask backend, and PostgreSQL database, deployed on a Kubernetes cluster managed by kOps, with Terraform handling AWS infrastructure provisioning.

The project covers the DevOps lifecycle, including Infrastructure as Code, containerization, Kubernetes orchestration, private networking, DNS management, SSL/TLS automation, persistent storage, health monitoring, resource management, and rolling deployments.

---

## Project Objectives

The main objectives of the project were to:

- Provision AWS infrastructure using Terraform
- Configure public and private subnet architecture
- Configure NAT Gateways for private subnet internet access
- Manage Terraform state remotely
- Build a Kubernetes cluster using kOps
- Containerize the application with Docker
- Store container images in Amazon ECR
- Deploy the frontend, backend, and PostgreSQL workloads to Kubernetes
- Configure Kubernetes Services and NGINX Ingress
- Configure DNS using Route53
- Configure HTTPS using cert-manager and Let's Encrypt
- Configure persistent storage for PostgreSQL
- Implement Kubernetes health probes
- Configure resource limits
- Configure rolling updates and application replicas
- Validate the deployment and troubleshoot infrastructure and application issues

---

## Architecture Overview

The project uses AWS infrastructure as the foundation, with Kubernetes managing the application workloads.

```text
                              Internet
                                  |
                                  v
                           Route53 / DNS
                                  |
                                  v
                         AWS Load Balancer
                                  |
                                  v
                           NGINX Ingress
                            /          \
                           /            \
                          v              v
                  Frontend Service   Backend Service
                       |   |             |   |
                       v   v             v   v
                  Frontend Pods      Backend Pods
                                          |
                                          v
                                  PostgreSQL Service
                                          |
                                          v
                                  PostgreSQL Pod
                                          |
                                          v
                                  Persistent Storage
```

The infrastructure layer is managed with Terraform, the Kubernetes cluster is managed with kOps, and the application workloads are deployed using Kubernetes manifests.

---

## Project Structure

```text
devops-capstone-aws-infrastructure/
├── docker-compose.yml            # Local application stack
├── terraform/                    # AWS Infrastructure (IaC)
│   ├── modules/                  # Reusable Terraform modules
│   │   ├── dns/                  # Route53 and DNS resources
│   │   ├── iam/                  # IAM roles and profiles
│   │   ├── kops/                 # kOps-related resources
│   │   └── vpc/                  # VPC, subnets, NAT gateways
│   ├── backend.tf                # Terraform backend configuration
│   ├── iam.tf                    # IAM resources
│   ├── kops-route53.tf           # kOps Route53 configuration
│   ├── kops-state-store.tf       # kOps S3 state store
│   ├── outputs.tf                # Terraform outputs
│   ├── provider.tf               # AWS provider
│   ├── route53.tf                # DNS configuration
│   ├── security-groups.tf        # AWS security groups
│   ├── state-backend.tf          # Remote Terraform state
│   ├── versions.tf               # Terraform and provider versions
│   └── vpc.tf                    # VPC infrastructure
├── k8s/                          # Kubernetes Manifests
│   ├── backend/
│   │   ├── backend-deployment.yaml
│   │   └── backend-service.yaml
│   ├── frontend/
│   │   ├── frontend-deployment.yaml
│   │   └── frontend-service.yaml
│   ├── postgres/
│   │   ├── postgres-deployment.yaml
│   │   ├── postgres-pvc.yaml
│   │   └── postgres-service.yaml
│   ├── secrets/
│   │   ├── backend-secret.yaml
│   │   └── postgres-secret.yaml
│   ├── cluster-issuer.yaml        # Let's Encrypt ClusterIssuer
│   ├── ingress.yaml               # NGINX Ingress rules
│   └── namespace.yaml             # TaskApp namespace
├── taskapp_backend/              # Flask REST API
├── taskapp_frontend/             # React TypeScript Frontend
├── docs/                          # Project Documentation
│   ├── architecture.md           # System architecture and design
│   ├── runbook.md                # Operational procedures
│   └── cost-analysis.md          # AWS cost analysis
├── screenshots/                  # Project validation screenshots
├── scripts/
│   └── destroy.sh                # Infrastructure cleanup script
└── README.md                     # Project documentation
```

The repository is organized into infrastructure, Kubernetes manifests, application source code, documentation, scripts, and project evidence.

---

## AWS Infrastructure

The AWS infrastructure was provisioned using Terraform.

### VPC

A dedicated VPC was configured with:

```text
CIDR: 10.0.0.0/16
```

The network contains three public subnets and three private subnets.

### Public Subnets

```text
10.0.1.0/24
10.0.2.0/24
10.0.3.0/24
```

### Private Subnets

```text
10.0.11.0/24
10.0.12.0/24
10.0.13.0/24
```

### Network Components

The infrastructure includes:

- VPC
- Internet Gateway
- Public route tables
- Private route tables
- NAT Gateways
- Elastic IPs
- Security groups
- IAM roles and instance profiles
- Route53 DNS resources
- Amazon S3 for Terraform state
- DynamoDB for state locking

The public and private subnet separation provides a network boundary between internet-facing infrastructure and private workloads.

---

## Infrastructure as Code with Terraform

Terraform was used to provision and manage the AWS infrastructure.

The Terraform configuration is organized into reusable modules:

```text
terraform/modules/
├── dns/
├── iam/
├── kops/
└── vpc/
```

Terraform manages infrastructure components including networking, IAM, Route53, kOps-related resources, and remote state resources.

### Remote Terraform State

Terraform state was configured to use Amazon S3 for remote storage and DynamoDB for state locking.

This provides a centralized location for Terraform state and helps prevent conflicting infrastructure changes.

---

## Docker Containerization

The application was containerized before being deployed to Kubernetes.

Separate Dockerfiles are provided for the frontend and backend:

```text
taskapp_frontend/Dockerfile
taskapp_backend/Dockerfile
```

Docker Compose was used to validate the application locally with:

- Frontend
- Backend
- PostgreSQL

This provided an initial validation of the application and its dependencies before moving the workloads to Kubernetes.

### Docker Compose Validation

During local validation, a port conflict was encountered and investigated before the Docker Compose stack was successfully started.

![Docker Compose Validation](screenshots/docker-compose-validation.png)

The final validation confirmed that the frontend, backend, and PostgreSQL containers were running.

---

## Kubernetes Cluster

The Kubernetes cluster was created and managed using **kOps**.

Cluster name:

```text
k8s.novaracloud.online
```

The cluster provides the platform for running the containerized application workloads on AWS.

Kubernetes is responsible for:

- Workload scheduling
- Pod management
- Service discovery
- Application networking
- Health checks
- Rolling updates
- Persistent storage
- Ingress routing

---

## Kubernetes Application Deployment

The Kubernetes manifests are separated by application component.

```text
k8s/
├── backend/
├── frontend/
├── postgres/
├── secrets/
├── cluster-issuer.yaml
├── ingress.yaml
└── namespace.yaml
```

This structure keeps the frontend, backend, database, networking, certificates, namespace, and configuration resources organized separately.

### Backend Deployment

The Flask backend is deployed with Gunicorn and configured with multiple replicas.

The backend deployment includes:

- Replica configuration
- RollingUpdate strategy
- Resource limits
- Liveness probe
- Readiness probe
- Container image from Amazon ECR

![Kubernetes Backend Validation](screenshots/kubernetes-backend-validation.png)

The health probes allow Kubernetes to determine whether the backend is alive and ready to receive traffic.

### Frontend Deployment

The React frontend is built as a production application and served using NGINX.

The frontend is deployed as multiple replicas and exposed internally through a Kubernetes Service.

NGINX Ingress then routes incoming traffic to the appropriate frontend service.

### Application Deployment

The deployed TaskApp is accessible through the custom domain.

![TaskApp Dashboard](screenshots/dashboard.png)

---

## PostgreSQL and Persistent Storage

PostgreSQL 16 is deployed inside the Kubernetes cluster.

The database configuration includes:

- PostgreSQL Deployment
- PostgreSQL Service
- PersistentVolumeClaim
- Persistent storage

The PersistentVolumeClaim provides storage for PostgreSQL data so that database data is not dependent only on the lifecycle of a PostgreSQL pod.

---

## Kubernetes Networking

Kubernetes Services provide internal communication between the application components.

The deployment contains services for:

```text
Frontend
Backend
PostgreSQL
```

Service connectivity was tested from within the Kubernetes environment to verify that the application components could communicate correctly.

![Kubernetes Service Validation](screenshots/kubernetes-service-validation.png)

---

## NGINX Ingress

NGINX Ingress is used to route incoming traffic based on hostname.

The application uses:

```text
taskapp.novaracloud.online
api.novaracloud.online
```

Traffic is routed to the appropriate Kubernetes Service based on the requested hostname.

This provides a single ingress layer for routing external requests to the frontend and backend services.

---

## DNS Configuration

The custom domain:

```text
novaracloud.online
```

was purchased through GoDaddy.

The domain nameservers were configured to delegate DNS management to Amazon Route53.

Route53 was then used to manage the DNS records required for the application.

![GoDaddy Nameserver Configuration](screenshots/godaddy-nameservers.png)

The resulting application endpoints are:

```text
https://taskapp.novaracloud.online
https://api.novaracloud.online
```

---

## HTTPS with cert-manager and Let's Encrypt

HTTPS was configured using:

- cert-manager
- Let's Encrypt
- Kubernetes ClusterIssuer
- NGINX Ingress

cert-manager was used to obtain and manage the TLS certificate for the application.

![SSL Certificate](screenshots/ssl-certificate.png)

The application can therefore be accessed securely over HTTPS.

---

## Application Health Checks

The backend exposes a health endpoint:

```text
/api/health
```

The endpoint was used to verify that the backend was running and that it could communicate successfully with PostgreSQL.

![API Health Check](screenshots/api-health.png)

A successful health response confirmed the backend and database connection were functioning correctly.

---

## Resource Management and Health Probes

Resource limits were configured for the Kubernetes workloads to provide controlled resource consumption.

The backend deployment includes resource configuration together with:

- Liveness probes
- Readiness probes
- Multiple replicas
- Rolling update configuration

These configurations allow Kubernetes to manage application availability and replace unhealthy or outdated pods in a controlled way.

---

## Rolling Updates

The frontend and backend deployments use Kubernetes rolling update strategies.

During an update, Kubernetes gradually replaces existing pods with new pods rather than removing all application instances at once.

This provides a controlled deployment process and helps reduce application downtime during updates.

---

## Issues Encountered and Fixes

One of the most important parts of this project was troubleshooting issues that appeared during deployment.

### Kubernetes API Health Check Issue

During the Kubernetes cluster deployment, the AWS load balancer health check was configured to use an SSL health check on port 443.

The Kubernetes API endpoint returned an authentication response to the unauthenticated health check request, causing the health check to fail.

After investigating the behaviour, the health check was changed from:

```text
SSL : 443
```

to:

```text
TCP : 443
```

This allowed the load balancer to verify TCP connectivity to the Kubernetes API without requiring an authenticated HTTP response.

The cluster could then be validated successfully.

This was an important troubleshooting lesson from the project: a health-check failure does not always mean that the underlying service is unavailable. The health-check method itself must also match how the service responds.

### Docker Port Conflict

During local Docker Compose testing, a port conflict prevented the application stack from starting correctly.

The process using the port was investigated, the Docker Compose environment was stopped, and the stack was started again successfully.

This was part of the local validation process before moving the application to Kubernetes.

---

## Application Stack

| Component | Technology | Deployment |
|---|---|---|
| Frontend | React, TypeScript, Vite, Tailwind CSS, NGINX | Kubernetes |
| Backend | Flask, Python, Gunicorn | Kubernetes |
| Database | PostgreSQL 16 | Kubernetes |
| Container Registry | Amazon ECR | AWS |
| Ingress | NGINX Ingress | Kubernetes |
| DNS | Route53 | AWS |
| TLS | cert-manager, Let's Encrypt | Kubernetes |

---

## Technology Stack

| Category | Technologies |
|---|---|
| Cloud | AWS |
| Infrastructure as Code | Terraform |
| Containerization | Docker, Docker Compose |
| Kubernetes | Kubernetes, kOps |
| Container Registry | Amazon ECR |
| Frontend | React, TypeScript, Vite, Tailwind CSS |
| Web Server | NGINX |
| Backend | Flask, Python, Gunicorn |
| Database | PostgreSQL 16 |
| Ingress | NGINX Ingress |
| DNS | Amazon Route53, GoDaddy |
| TLS | cert-manager, Let's Encrypt |
| State Management | Amazon S3, DynamoDB |
| Storage | Kubernetes PersistentVolumeClaim / AWS EBS |
| Testing | Pytest, API health checks |

---

## Validation and Testing

The deployment was validated at multiple layers.

### Kubernetes Cluster

```bash
kops validate cluster \
  --name k8s.novaracloud.online \
  --state s3://novara-capstone-kops-state-chianthony66
```

### Kubernetes Nodes

```bash
kubectl get nodes
```

### Application Pods

```bash
kubectl get pods -n taskapp
```

### Services

```bash
kubectl get services -n taskapp
```

### Ingress

```bash
kubectl get ingress -n taskapp
```

### Backend Health

```bash
curl https://api.novaracloud.online/api/health
```

These checks were used to validate cluster health, workload status, service availability, ingress configuration, and backend/database connectivity.

---

## Live Application

| Endpoint | URL |
|---|---|
| Frontend | https://taskapp.novaracloud.online |
| Backend API | https://api.novaracloud.online |
| API Health | https://api.novaracloud.online/api/health |

---

## Demo Video

[Watch Full Demo Video](https://drive.google.com/file/d/12MI9lUjacaVBUzAhi_OjcsEBf3KEuLYY/view)

---

## Documentation

Additional project documentation is available in the `docs/` directory.

### Architecture

```text
docs/architecture.md
```

Contains additional architecture documentation for the project.

### Runbook

```text
docs/runbook.md
```

Contains operational and deployment procedures.

### Cost Analysis

```text
docs/cost-analysis.md
```

Contains the project's AWS cost considerations.

---

## Cleanup

A cleanup script is provided for removing the deployed infrastructure:

```bash
./scripts/destroy.sh
```

Before running the script, review the resources that will be affected and confirm that they are the intended resources.

---

## Key Achievements

Through this project, I worked with:

- AWS infrastructure provisioning using Terraform
- Terraform remote state management
- VPC networking
- Public and private subnets
- NAT Gateways
- IAM configuration
- Docker containerization
- Docker Compose
- Amazon ECR
- Kubernetes cluster management using kOps
- Kubernetes Deployments and Services
- Kubernetes persistent storage
- NGINX Ingress
- Route53 DNS
- cert-manager and Let's Encrypt
- HTTPS
- Kubernetes health probes
- Resource limits
- Rolling updates
- Application validation
- Infrastructure troubleshooting

---

## Lessons Learned

This project reinforced that DevOps is not only about knowing individual tools.

The different components need to work together:

```text
Terraform
    ↓
AWS Infrastructure
    ↓
Docker Images
    ↓
kOps / Kubernetes
    ↓
Deployments & Services
    ↓
NGINX Ingress
    ↓
Route53
    ↓
HTTPS
    ↓
Application
```

When a deployment fails, understanding how these layers interact makes it easier to investigate the problem and identify where the failure is occurring.

The Kubernetes API health-check issue was a practical example of this. The cluster was investigated through the load balancer health-check behaviour until the configuration mismatch was identified and corrected.

---

## Author

**Anthony Chidi**

**DevOps Engineer | Cloud Infrastructure | Kubernetes | Terraform**
