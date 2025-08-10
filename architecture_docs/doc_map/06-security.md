# 06 — Security & Compliance

## Overview

Security is a **first-class priority** for Innovate Inc. because the platform handles sensitive user data and will operate at increasing scale.  
Our strategy applies **defense in depth** across:
- Cloud accounts/projects
- Network design
- Kubernetes cluster and workloads
- Application code
- Data storage and backups

---

## Cloud-Level Security

### Identity & Access Management (IAM)
- **AWS IAM Identity Center (SSO)** for centralized user access
- **Least Privilege Principle**:
  - Role-based permission sets (`ReadOnly`, `DevOpsEngineer`, `NetworkAdmin`, `SecurityAdmin`)
  - Environment/account separation to limit blast radius
- **Multi-Factor Authentication (MFA)** required for all accounts
- **Service Control Policies (SCPs)** to:
  - Enforce encryption
  - Restrict disallowed services
  - Deny creation of public S3 buckets or unencrypted resources

### Logging & Monitoring
- **CloudTrail** organization-wide logging to a central S3 bucket (Security account)
- **AWS Config** to track resource compliance
- **GuardDuty** for threat detection
- **Security Hub** for aggregated findings

---

## Network Security

- **Zero-Trust Principles** within VPC:
  - Only explicitly allowed Security Group rules
  - NACLs to restrict subnet-level access
- **Ingress**:
  - AWS WAF in front of CloudFront and ALB
  - TLS 1.2+ enforced
- **Egress**:
  - NAT Gateway for outbound traffic from private subnets
  - VPC Endpoints for AWS services to avoid public internet exposure
- **Private Subnets** for databases and sensitive workloads

---

## Kubernetes Security

### Cluster Access
- No direct developer access to Kubernetes API in production
- All deployments via Argo CD (GitOps)
- **RBAC** tied to IAM roles via IRSA (IAM Roles for Service Accounts)

### Workload Hardening
- Pod Security Standards (Baseline/Restricted) enforced with Kyverno or OPA Gatekeeper
- Namespaces for multi-tenancy and resource isolation
- Read-only root filesystem where possible
- Drop all Linux capabilities not required by workloads

### Supply Chain Security
- All images built in CI pipeline and stored in ECR/Artifact Registry
- **Image Signing** with Cosign; verify signatures before deployment
- **Image Scanning** on push and nightly

---

## Secrets Management

- **AWS Secrets Manager** for storing sensitive values (DB creds, API keys)
- Synced to Kubernetes with **External Secrets Operator**
- Application pods consume secrets via environment variables or mounted volumes
- No secrets stored in Git or hardcoded into images

---

## Data Protection

- **Encryption at Rest**:
  - AWS KMS CMK for S3, EBS, RDS/Aurora
  - Enforce CMK usage with SCPs
- **Encryption in Transit**:
  - TLS for all service-to-service communication
- **Database Security**:
  - Private subnet deployment
  - Restricted SG ingress only from application nodes

---

## GCP Alternative

- Use **Google Cloud IAM** with Organization Policies for least privilege
- Enable **Cloud Audit Logs**, **Security Command Center**, and **Event Threat Detection**
- Use **Cloud Armor** for WAF
- Store secrets in **Secret Manager** and sync via External Secrets Operator
- Same Kubernetes hardening practices via GKE RBAC and Pod Security Admission
