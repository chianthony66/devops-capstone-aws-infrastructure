# DevOps Capstone Project — Cloud-Native TaskApp Deployment on AWS

**Author:** Anthony Chidi
**Program:** TS Academy DevOps Engineering 2026
**GitHub:** https://github.com/chianthony66/devops-capstone-aws-infrastructure

---

## Live Application

| Endpoint | URL |
|----------|-----|
| Frontend | https://taskapp.novaracloud.online |
| Backend API | https://api.novaracloud.online |
| API Health | https://api.novaracloud.online/api/health |

---

## Project Summary

This capstone project demonstrates the design, provisioning, and deployment of a production-grade cloud-native infrastructure on AWS. The application is a full-stack Task Management system (React frontend, Flask backend, PostgreSQL database) deployed on a Kubernetes cluster managed by kOps, with Terraform handling all AWS infrastructure provisioning.

The project covers the full DevOps lifecycle: Infrastructure as Code, container orchestration, private networking, DNS management, SSL/TLS automation, persistent storage, and zero-downtime deployments.

---

## Tech Stack

### Infrastructure
- **Terraform** — Infrastructure as Code (VPC, subnets, NAT Gateways, Route53, S3, DynamoDB, IAM)
- **AWS** — Cloud provider (us-east-1 region)
- **kOps** — Kubernetes cluster lifecycle management
- **S3** — Terraform remote state and kOps state store
- **DynamoDB** — Terraform state locking
- **ECR** — Private container image registry

### Kubernetes
- **kOps** — Cluster provisioning and management
- **Calico** — Container Network Interface (CNI)
- **NGINX Ingress Controller** — Traffic routing and load balancing
- **cert-manager** — Automated SSL certificate management
- **Let's Encrypt** — Free SSL certificates

### Application
- **Frontend** — React, TypeScript, Vite, Tailwind CSS, served by Nginx
- **Backend** — Python Flask, SQLAlchemy, JWT authentication, Gunicorn
- **Database** — PostgreSQL 16 with EBS persistent storage

### DNS & SSL
- **Route53** — DNS hosted zone
- **GoDaddy** — Domain registrar (NS delegated to Route53)
- **Let's Encrypt** — Valid SSL certificates with auto-renewal

---

## Architecture Overview

```
Internet
    │
    ▼
Route53 (novaracloud.online)
    │
    ▼
Classic ELB (NGINX Ingress Load Balancer)
    │
    ▼
NGINX Ingress Controller
    ├── taskapp.novaracloud.online ──► Frontend Pods (React/Nginx) x2
    └── api.novaracloud.online    ──► Backend Pods (Flask) x2
                                              │
                                              ▼
                                       PostgreSQL Pod x1
                                              │
                                              ▼
                                       EBS Persistent Volume
```

### AWS Network Architecture
- **VPC CIDR:** 10.0.0.0/16
- **Public Subnets:** 10.0.1.0/24, 10.0.2.0/24, 10.0.3.0/24 (us-east-1a/b/c)
- **Private Subnets:** 10.0.11.0/24, 10.0.12.0/24, 10.0.13.0/24 (us-east-1a/b/c)
- **NAT Gateways:** 3 (one per AZ for high availability)
- **Internet Gateway:** 1

### Kubernetes Cluster
- **Cluster:** k8s.novaracloud.online
- **Topology:** Private (all nodes in private subnets, no public IPs)
- **Control Plane:** 1x t3.small in us-east-1a
- **Worker Nodes:** 2x t3.small in us-east-1a
- **Kubernetes Version:** v1.32.0

---

## Repository Structure

```
devops-capstone-aws-infrastructure/
├── terraform/                    # AWS Infrastructure (IaC)
│   ├── modules/                  # Reusable Terraform modules
│   │   ├── vpc/                  # VPC, subnets, NAT gateways
│   │   ├── iam/                  # IAM roles and profiles
│   │   └── dns/                  # Route53 hosted zone
│   ├── vpc.tf                    # Deployed VPC infrastructure
│   ├── iam.tf                    # Deployed IAM resources
│   ├── route53.tf                # Deployed DNS configuration
│   ├── backend.tf                # S3 state bucket
│   ├── state-backend.tf          # Remote state configuration
│   ├── kops-state-store.tf       # kOps S3 bucket
│   ├── provider.tf               # AWS provider
│   └── outputs.tf                # Output values
├── k8s/                          # Kubernetes Manifests
│   ├── namespace.yaml
│   ├── cluster-issuer.yaml       # Let's Encrypt ClusterIssuer
│   ├── ingress.yaml              # NGINX Ingress rules
│   ├── secrets/
│   │   ├── postgres-secret.yaml
│   │   └── backend-secret.yaml
│   ├── postgres/
│   │   ├── postgres-pvc.yaml
│   │   ├── postgres-deployment.yaml
│   │   └── postgres-service.yaml
│   ├── backend/
│   │   ├── backend-deployment.yaml
│   │   └── backend-service.yaml
│   └── frontend/
│       ├── frontend-deployment.yaml
│       └── frontend-service.yaml
├── taskapp_backend/              # Flask REST API
├── taskapp_frontend/             # React TypeScript Frontend
├── docs/                         # Documentation
│   ├── architecture.md           # System architecture & design decisions
│   ├── runbook.md                # Operational procedures
│   └── cost-analysis.md         # Monthly cost estimation
└── scripts/
    └── destroy.sh                # Infrastructure cleanup script
```

---

## Application Stack

| Component | Technology | Replicas | Memory Limit |
|-----------|-----------|----------|-------------|
| Frontend | React + Nginx | 2 | 128Mi |
| Backend | Flask + Gunicorn | 2 | 526Mi |
| Database | PostgreSQL 16 | 1 | 256Mi |

---

## Key Features Implemented

- **Infrastructure as Code** — All AWS resources managed via Terraform
- **Remote State** — S3 backend with DynamoDB state locking
- **Reusable Modules** — Terraform modules for VPC, IAM, and DNS
- **Private Topology** — All nodes in private subnets with no public IPs
- **High Availability** — NAT Gateways in all 3 AZs
- **HTTPS** — Valid SSL certificates via Let's Encrypt and cert-manager
- **Zero-Downtime Deployments** — Rolling update strategy
- **Persistent Storage** — EBS-backed PersistentVolume for PostgreSQL
- **Resource Limits** — CPU and memory limits on all containers
- **Health Checks** — Liveness and readiness probes on all containers
- **Private Container Registry** — ECR for Docker images

---

## Constraints & Workarounds

| Constraint | Workaround |
|------------|-----------|
| NLB creation blocked on AWS account | Used Classic ELB instead |
| 8 vCPU account limit | Used t3.small (2 vCPUs) instead of t3.medium |
| Single control plane (vCPU limit) | Documented HA design intent with 3 instance groups |
| AWS Support case pending 21+ days | Applied account workarounds throughout |

---

## Quick Start

See [Runbook](docs/runbook.md) for full step-by-step deployment instructions.

---

## Documentation

- [Architecture](docs/architecture.md) — System design, network topology, design decisions
- [Runbook](docs/runbook.md) — Deployment, scaling, troubleshooting procedures
- [Cost Analysis](docs/cost-analysis.md) — Monthly cost breakdown and optimization strategies

---

## Cleanup

To destroy all infrastructure and avoid ongoing AWS charges:

```bash
./scripts/destroy.sh
```

---

## Validation Evidence

```bash
# Cluster validation
kops validate cluster --name k8s.novaracloud.online \
  --state s3://novara-capstone-kops-state-chianthony66

# Node status
kubectl get nodes

# Pod status
kubectl get pods -n taskapp

# API health check
curl https://api.novaracloud.online/api/health
```

---

## Live Application Evidence

### Screenshots

**Login Page with Valid SSL Certificate**
![SSL Certificate](screenshots/ssl-certificate.png)

**Dashboard - Kanban Board**
![Dashboard](screenshots/dashboard.png)

**Creating a Task**
![Create Task](screenshots/create-task.png)

**Task Created Successfully**
![Task Created](screenshots/task-created.png)

**API Health Check - Database Connected**
![API Health](screenshots/api-health.png)

**GoDaddy DNS Delegated to Route53**
![DNS Delegation](screenshots/godaddy-nameservers.png)

### Demo Video
[Watch Full Demo Video](https://drive.google.com/file/d/12MI9lUjacaVBUzAhi_OjcsEBf3KEuLYY/view?usp=sharing)

---
*Capstone Project — TS Academy DevOps Engineering Program 2026*
*Author: Anthony Chidi*
