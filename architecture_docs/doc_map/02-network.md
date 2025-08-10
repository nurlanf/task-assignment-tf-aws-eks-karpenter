# 02 — Network Design

## Overview

A secure and scalable network architecture is the foundation for Innovate Inc.’s cloud infrastructure.  
We recommend a **hub-and-spoke model** with isolated environments, using **AWS VPC** or **GCP VPC** per environment.

The design ensures:
- **Multi-AZ high availability**
- **Private subnets** for workloads and databases
- **Public subnets** only for ingress and managed services
- **VPC endpoints** to reduce public internet exposure

---

## AWS VPC Design

### Per-Environment VPC

- **Region**: Primary region (e.g., `eu-central-1`)  
- **CIDR**: `/16` per VPC to allow future expansion
- **Subnets**:  
  - **3 Public Subnets** (one per AZ) — ALB, NAT Gateways
  - **3 Private App Subnets** (one per AZ) — EKS worker nodes, app services
  - **3 Private Data Subnets** (one per AZ) — Aurora PostgreSQL, ElastiCache

### Example CIDR Layout
| Subnet Type  | AZ             | CIDR         |
|--------------|---------------|--------------|
| Public       | eu-central-1a | 10.0.0.0/24  |
| Public       | eu-central-1b | 10.0.1.0/24  |
| Public       | eu-central-1c | 10.0.2.0/24  |
| Private App  | eu-central-1a | 10.0.10.0/24 |
| Private App  | eu-central-1b | 10.0.11.0/24 |
| Private App  | eu-central-1c | 10.0.12.0/24 |
| Private Data | eu-central-1a | 10.0.20.0/24 |
| Private Data | eu-central-1b | 10.0.21.0/24 |
| Private Data | eu-central-1c | 10.0.22.0/24 |

---

## Network Security

### Ingress Control
- **AWS WAF** in front of CloudFront and ALB
- ALB allows only HTTPS (TLS 1.2+), redirect HTTP → HTTPS
- ACM-managed certificates for TLS

### Internal Traffic Control
- **Security Groups**:
  - ALB → EKS ingress pods (HTTP/HTTPS)
  - EKS → Aurora PostgreSQL (5432)
  - EKS → Redis (6379)
- **NACLs**:
  - Deny all inbound to private subnets except from allowed SGs
  - Restrict egress where possible

### Outbound Traffic
- NAT Gateways in each AZ for private subnet egress
- **VPC Endpoints** (Gateway + Interface) for S3, ECR, Secrets Manager, SSM

---

## Connectivity & Expansion

- **Multi-Account Networking**:
  - Use AWS Transit Gateway or VPC peering to connect accounts if needed
- **PrivateLink** for SaaS integrations
- **Multi-Region** readiness:
  - Global CloudFront distribution
  - Cross-region database replication
  - Route 53 for failover

---

## GCP Equivalent

- **VPC**: One per environment
- **Subnets**: Regional subnets with similar segmentation:
  - Public Subnets for ingress
  - Private App Subnets for GKE nodes
  - Private Data Subnets for Cloud SQL
- **Cloud Armor** for WAF
- **Private Service Connect** for managed service access without public IPs
- **VPC Peering** or **Shared VPC** for multi-project networking

---

## Best Practices

1. **Least Privilege at the Network Level** — Lock down Security Groups and firewall rules.
2. **Separate App and Data Subnets** — Helps enforce tiered security.
3. **Use VPC Endpoints** — Reduce NAT Gateway costs and improve security.
4. **Automate with IaC** — Define all VPCs, subnets, and routing via Terraform.
5. **Document CIDR allocations** — Avoid conflicts in future expansions.
