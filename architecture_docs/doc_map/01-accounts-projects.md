# 01 — Cloud Environment Structure

## Overview

A well-structured cloud environment is essential for scalability, security, and operational efficiency.  
For Innovate Inc., we recommend starting with **AWS Organizations** (or **GCP Resource Hierarchy**) to segment workloads, isolate environments, and simplify billing.

---

## AWS Environment Structure

### Recommended Accounts

| Account Name       | Purpose |
|--------------------|---------|
| **Management**     | Centralized management of AWS Organizations, IAM Identity Center (SSO), billing, and budgets. |
| **Security**       | Centralized security tooling — AWS GuardDuty, Security Hub, Audit CloudTrail, and KMS key management. |
| **Shared Services**| Centralized CI/CD, container registry (ECR), artifact storage (S3), and shared VPC endpoints. |
| **Development**    | Non-production workloads for feature development, integration, and rapid iteration. |
| **Staging**        | Pre-production environment for QA, load testing, and deployment validation. |
| **Production**     | Mission-critical workloads with strict change control and monitoring. |

> **Total**: 6 accounts (can start with 4–5 and split later).

---

### Why Multiple Accounts?

- **Isolation** — Prevents blast radius across environments.
- **Security** — Apply Service Control Policies (SCPs) to restrict certain APIs, enforce encryption, and deny public access by default.
- **Billing** — Separate cost tracking per account with consolidated billing.
- **Access Control** — Granular IAM Identity Center permissions per account.

---

### Identity & Access Management

- **IAM Identity Center (SSO)** for centralized identity management.
- **Permission sets** assigned per role:
  - `ReadOnly`
  - `DevOpsEngineer`
  - `NetworkAdmin`
  - `SecurityAdmin`
- Enforce **least privilege** by default.
- MFA required for all accounts.

---

### Environment Strategy

| Environment | Purpose | Key Characteristics |
|-------------|---------|---------------------|
| **Dev**     | Fast iteration & testing | Lower cost instance types, spot usage, relaxed scaling policies |
| **Stage**   | Pre-production validation | Mirrors production architecture, used for load tests |
| **Prod**    | Live workloads | High availability, strict security, monitored SLAs |

---

## GCP Equivalent

If Innovate Inc. chooses GCP:

- Use **1 GCP Organization** with **separate projects** per environment:
  - `innovate-mgmt` (billing, IAM, org policies)
  - `innovate-security` (security tooling, logs, SIEM integrations)
  - `innovate-shared` (CI/CD, artifact registry, shared networking)
  - `innovate-dev`, `innovate-stage`, `innovate-prod` (application workloads)

- Use **Folders** in the GCP Resource Hierarchy to group projects (e.g., `/NonProd`, `/Prod`).
- Apply **Organization Policies** to enforce region restrictions, disable risky services, and require CMEK encryption.

---

## Best Practices

1. **Tagging / Labeling**
   - AWS: Enforce tags like `Environment`, `Owner`, `CostCenter`, `AppName`.
   - GCP: Use labels for the same metadata.
2. **Budget Alerts**
   - Create budgets per environment/account/project.
3. **Security Baselines**
   - Use AWS Config rules or GCP Security Command Center to enforce compliance.
4. **Logging & Auditing**
   - Aggregate logs centrally in the Security account/project.
5. **Growth Path**
   - Start small (combined Security + Management) and split accounts/projects as workloads grow.
