# 09 — GCP Alternative Architecture (GKE-based)

## Overview

This document outlines the GCP equivalent of the AWS-first design for Innovate Inc.  
The architecture keeps the **same principles**:
- Managed Kubernetes for scalability
- Strong security controls
- GitOps-first application delivery
- Cost-conscious resource allocation
- Automated observability

---

## Environment Structure

### GCP Resource Hierarchy
- **Organization** — Single top-level org
- **Folders**:
  - `/Shared` — Management, Security, and Shared Services projects
  - `/NonProd` — Development and Staging projects
  - `/Prod` — Production projects
- **Projects**:
  - `innovate-mgmt` — Billing, IAM, org policies
  - `innovate-security` — Centralized security tooling (Security Command Center, logs)
  - `innovate-shared` — CI/CD, Artifact Registry, networking
  - `innovate-dev`, `innovate-stage`, `innovate-prod` — Workload hosting

---

## Networking

- **VPC per Environment** with regional subnets
- **Subnet Segmentation**:
  - Public subnets for ingress
  - Private app subnets for GKE nodes
  - Private data subnets for Cloud SQL
- **Ingress Security**:
  - Cloud Armor (WAF)
  - HTTPS load balancers with managed SSL certs
- **Private Service Connect** for GCP-managed services
- **Shared VPC** for multi-project networking

---

## Compute Platform (GKE)

- **GKE Standard** clusters per environment
- **Node Pools**:
  - On-demand nodes for critical workloads
  - Preemptible VMs for cost savings
- **Autoscaling**:
  - Cluster Autoscaler for node scaling
  - HPA/VPA for workload scaling
- **Ingress Controller**:
  - GKE Ingress with HTTP(S) Load Balancing
  - Managed certificates via Google Certificate Manager

---

## CI/CD & GitOps

- Infrastructure:
  - Terraform/Terragrunt to provision GKE, networking, IAM, and core components
  - Core add-ons: Argo CD, ExternalDNS (Cloud DNS), External Secrets Operator
- Applications:
  - Argo CD App of Apps model for workloads and add-ons
  - Artifact Registry for image storage
  - Image scanning enabled
- Secrets:
  - Stored in GCP Secret Manager
  - Synced to Kubernetes via External Secrets Operator

---

## Database

- **Cloud SQL for PostgreSQL (HA)**:
  - Private IP access only
  - Automated backups + PITR
  - Cross-region read replicas for DR
- **Encryption**:
  - CMEK with Cloud KMS
- **Access Control**:
  - IAM integration with Cloud SQL Auth Proxy (optional)
  - Service accounts for workloads

---

## Observability

- **kube-prometheus-stack** deployed via Argo CD
- Grafana + Prometheus self-managed in-cluster
- Sidecar automation for dashboards, datasources, and alerts from GitOps repo
- **Cloud Logging & Monitoring** for GCP service metrics and logs

---

## Security

- **IAM**:
  - Principle of least privilege
  - Separate service accounts per workload
  - Organization Policies to enforce encryption and restrict API usage
- **Cloud Armor** for WAF protection
- **Security Command Center** for threat detection
- **VPC Service Controls** to restrict data exfiltration

---

## Cost & Scaling

- Use **Committed Use Discounts** for baseline workloads
- Preemptible VMs for stateless workloads
- Lifecycle rules on Cloud Storage buckets
- Cloud Billing Budgets and BigQuery for cost reporting
- Scale Prometheus retention and replicas based on environment

---

## Disaster Recovery

- **Cloud SQL cross-region replicas**
- Multi-region GKE clusters for high availability
- Cloud DNS failover for routing to DR region
- GitOps repo applied to DR cluster for workload restoration
