# 04 — Containerization & CI/CD

## Overview

All Innovate Inc. workloads will be containerized for deployment on EKS (or GKE) and delivered using a **GitOps-first** approach.  
The process is designed for:
- Consistency across environments
- Secure and reproducible builds
- Integration with infrastructure-as-code (Terraform/Terragrunt)
- Minimal direct access to Kubernetes clusters

---

## Image Build Strategy

### Base Images
- Use **minimal base images** for security and performance:
  - Backend: `python:3.12-slim`
  - Frontend build: `node:lts` → static assets served from S3 + CloudFront
  - Final images: distroless or slim runtime layers

### Multi-Stage Builds
- **Backend (Flask)**:
  - Stage 1: Install dependencies in a builder image
  - Stage 2: Copy into slim runtime image
- **Frontend (React)**:
  - Stage 1: Install dependencies, run `npm run build`
  - Stage 2: Copy built `/build` directory to Nginx or upload to S3 for SPA hosting

### Security Scanning
- Enable **image scanning on push** in ECR (AWS) or Artifact Registry (GCP)
- Run scheduled scans for vulnerabilities
- Enforce build pipeline failure on high-severity CVEs

---

## Registry Strategy

**AWS**:
- Private **Amazon ECR** repositories for backend, frontend, and supporting services
- Lifecycle policies to remove unused images

**GCP**:
- **Artifact Registry** repositories
- Similar lifecycle management

---

## CI/CD Flow

### Infrastructure Layer
- **Terraform/Terragrunt** provisions:
  - EKS/GKE cluster
  - Core cluster add-ons (Argo CD, Karpenter, AWS LB Controller, ExternalDNS, External Secrets)
- Argo CD bootstrapped with an **App of Apps** pointing to the GitOps repository

### Application Layer
- CI pipeline builds and pushes container images to the registry
- Once the image is published:
  - Update the **Helm values file** in the GitOps repository (image tag, checksum)
  - Commit + push to main branch
  - Argo CD detects the change and deploys automatically

---

## Secrets & Configuration Management

- All sensitive values stored in **AWS Secrets Manager** (or GCP Secret Manager)
- Synced to Kubernetes with **External Secrets Operator**
- Configurations stored as **ConfigMaps** in the GitOps repository
- Argo CD ensures configurations are always reconciled to Git state


---

## Benefits of This Approach

- **Single Source of Truth** — All cluster changes managed via Git
- **Reduced CI/CD Costs** — No runner-to-cluster access; Argo CD handles deployment
- **Security** — Minimal attack surface; signed images; Git-based RBAC for deployments
- **Consistency** — Identical process for all environments

---

## GCP Alternative

- Replace ECR with **Artifact Registry**
- Cloud Build instead of GitHub Actions/GitLab CI for image building (optional)
- Same GitOps workflow with Argo CD for deployment
