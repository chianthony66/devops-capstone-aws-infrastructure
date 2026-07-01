# Architecture Documentation

## Author
- Name: Anthony Chidi
- Program: TS Academy DevOps Engineering 2026
- GitHub: https://github.com/chianthony66/devops-capstone-aws-infrastructure

## Project Overview
TaskApp is a full-stack task management application deployed on a
production-grade Kubernetes cluster on AWS using kOps and Terraform.

- Live URL: https://taskapp.novaracloud.online
- API URL: https://api.novaracloud.online
- Domain: novaracloud.online (DNS managed by AWS Route53)

## High-Level Architecture
Internet
    |
Route53 (novaracloud.online)
    |
Classic ELB (NGINX Ingress Load Balancer)
    |
NGINX Ingress Controller
    |-- taskapp.novaracloud.online --> Frontend (React/Nginx) x2 pods
    |-- api.novaracloud.online --> Backend (Flask) x2 pods
                                        |
                                 PostgreSQL x1 pod
                                        |
                                 EBS Persistent Volume

## AWS Infrastructure

### VPC Design
| Resource        | Value                                      |
|-----------------|--------------------------------------------|
| VPC CIDR        | 10.0.0.0/16                                |
| Public Subnets  | 10.0.1.0/24, 10.0.2.0/24, 10.0.3.0/24    |
| Private Subnets | 10.0.11.0/24, 10.0.12.0/24, 10.0.13.0/24 |
| AZs             | us-east-1a, us-east-1b, us-east-1c        |
| NAT Gateways    | 3 (one per AZ for high availability)       |
| Internet GW     | 1                                          |

### Kubernetes Cluster
| Resource        | Value                    |
|-----------------|--------------------------|
| Cluster name    | k8s.novaracloud.online   |
| Topology        | Private subnets          |
| Control plane   | 1x t3.small in us-east-1a|
| Worker nodes    | 2x t3.small in us-east-1a|
| K8s version     | v1.32.0                  |
| CNI             | Calico                   |
| Load Balancer   | Classic ELB (public)     |

### Storage
| Resource            | Purpose                              |
|---------------------|--------------------------------------|
| S3 terraform state  | novara-capstone-tf-state-chianthony66|
| S3 kOps state       | novara-capstone-kops-state-chianthony66|
| DynamoDB            | terraform-state-locks                |
| EBS PersistentVolume| PostgreSQL database storage          |

## Application Stack
| Component  | Technology     | Replicas | Memory Limit |
|------------|----------------|----------|--------------|
| Frontend   | React + Nginx  | 2        | 128Mi        |
| Backend    | Flask + Gunicorn| 2       | 526Mi        |
| Database   | PostgreSQL 16  | 1        | 256Mi        |

## Terraform Module Structure
terraform/
├── modules/
│   ├── vpc/    - VPC, subnets, NAT gateways, route tables
│   ├── iam/    - IAM roles and instance profiles
│   └── dns/    - Route53 hosted zone
├── vpc.tf          (deployed infrastructure)
├── iam.tf          (deployed infrastructure)
├── route53.tf      (deployed infrastructure)
├── backend.tf
├── kops-state-store.tf
├── provider.tf
└── outputs.tf

## Security Model
- Nodes in private subnets with no public IPs
- NAT Gateways for outbound internet access
- Security groups with least-privilege rules
- Kubernetes Secrets for database credentials
- Let's Encrypt SSL certificates via cert-manager
- HTTPS enforced with HTTP to HTTPS redirect
- ECR for private container image storage

## Design Decisions and Constraints

### Classic ELB instead of NLB/ALB
AWS account restrictions prevented NLB and ALB creation.
Classic ELB was used as a workaround with TCP:443 health checks.

### t3.small instead of t3.medium
AWS account has an 8 vCPU limit. t3.small (2 vCPUs) allows
4 instances within quota. A vCPU limit increase request has
been pending with AWS Support for 21+ days.

### Single control plane instead of 3 masters
The 8 vCPU account limit prevents 3 active control plane nodes.
The cluster spec defines 3 control plane instance groups
demonstrating HA design intent. Full 3-master HA will be
enabled once vCPU limits are increased.

### Private topology
All worker nodes are in private subnets with no public IPs.
Only ELB endpoints are publicly accessible following
security best practices.
