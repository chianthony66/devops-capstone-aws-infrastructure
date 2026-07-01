# Cost Analysis

## Author: Anthony Chidi
## Program: TS Academy DevOps Engineering 2026

## Monthly Cost Estimate

### Compute (EC2)
| Resource | Type | Count | Cost/hr | Monthly |
|----------|------|-------|---------|---------|
| Control plane | t3.small | 1 | $0.0208 | $15.00 |
| Worker nodes | t3.small | 2 | $0.0208 | $30.00 |
| Total EC2 | | 3 | | $45.00 |

### Networking
| Resource | Count | Cost/hr | Monthly |
|----------|-------|---------|---------|
| NAT Gateway | 3 | $0.045 | $97.20 |
| Classic ELB | 1 | $0.025 | $18.00 |
| Data transfer | - | - | ~$5.00 |
| Total Networking | | | $120.20 |

### Storage
| Resource | Size | Cost/GB | Monthly |
|----------|------|---------|---------|
| EBS gp2 (postgres) | 8GB | $0.10 | $0.80 |
| S3 (terraform state) | <1GB | $0.023 | $0.02 |
| S3 (kOps state) | <1GB | $0.023 | $0.02 |
| ECR (images) | ~500MB | $0.10 | $0.05 |
| Total Storage | | | $0.89 |

### DNS & Certificates
| Resource | Monthly |
|----------|---------|
| Route53 Hosted Zone | $0.50 |
| Let's Encrypt SSL | $0.00 (free) |
| Total DNS | $0.50 |

### DynamoDB
| Resource | Monthly |
|----------|---------|
| State locking table | $0.00 (free tier) |

## Total Monthly Cost
| Category | Monthly Cost |
|----------|-------------|
| Compute | $45.00 |
| Networking | $120.20 |
| Storage | $0.89 |
| DNS | $0.50 |
| DynamoDB | $0.00 |
| **TOTAL** | **$166.59** |

## Cost Optimization Notes

### Current Constraints
- Using t3.small instead of t3.medium due to AWS account
  vCPU limits (8 vCPU maximum)
- Single control plane instead of 3 masters due to vCPU limit
- Classic ELB instead of NLB due to account restrictions

### Cost Reduction Strategies
1. Use Spot instances for worker nodes (50-70% savings)
2. Use t3.medium with 3 masters when vCPU limit is increased
3. Reduce NAT Gateways to 1 for non-production environments
4. Use Reserved Instances for 1-year commitment (30-40% savings)

### Production HA Cost (when limits lifted)
| Resource | Monthly |
|----------|---------|
| 3x t3.medium masters | $90.00 |
| 3x t3.medium workers | $90.00 |
| 3x NAT Gateways | $97.20 |
| Classic ELB | $18.00 |
| Storage | $0.89 |
| DNS | $0.50 |
| **TOTAL** | **$296.59** |

## AWS Credits
- Current credits remaining: $86.20
- Credits expiry: September 18, 2026
- Estimated project cost (4 days): ~$30-40
- Credits remaining after project: ~$46-56
