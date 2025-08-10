# Innovate Inc. — Cloud Architecture (AWS-first, GCP-ready)

## Project Brief

Innovate Inc. is a small startup developing a modern web application aimed at rapid market growth.  
The platform consists of a **single-page application (SPA)** frontend built with **React** and a **REST API** backend powered by **Python/Flask**, supported by a **PostgreSQL** database.

The initial expected traffic is modest — only a few hundred daily users — but the system is designed to handle a potential scale-up to **millions of users** as adoption grows.  
Because the application processes **sensitive user data**, strong security measures are essential across the stack.

Innovate Inc. is committed to a **continuous integration and continuous delivery (CI/CD)** workflow to ensure rapid iteration and consistent deployments.  
The target infrastructure will be deployed on a **major cloud provider** — either **AWS** or **GCP** — with a preference for **managed Kubernetes services** to ensure scalability, security, and operational efficiency.

---

## Purpose of This Repository

This repo hosts the proposed cloud architecture and implementation guidance for Innovate Inc., focusing on:
- Managed Kubernetes on AWS (EKS) or GCP (GKE)
- Secure-by-default networking and data protection
- Scalable, cost-aware infrastructure
- A CI/CD path aligned with GitOps best practices

---

## Documentation Map

1. [Cloud Environment Structure](doc_map/01-accounts-projects.md) — AWS/GCP accounts/projects, identity & access, environments
2. [Network Design](doc_map/02-network.md) — VPC/VNet design, subnets, routing, security controls
3. [Compute Platform (Kubernetes)](doc_map/03-kubernetes.md) — EKS/GKE cluster design, node groups, scaling, add-ons
4. [Containerization & CI/CD](doc_map/04-containerization.md) — Image build strategy, registry, CI/CD, GitOps workflow
5. [Database (PostgreSQL)](doc_map/05-database.md) — Service choice, HA/DR, backups, security
6. [Security & Compliance](doc_map/06-security.md) — Security controls, compliance baselines, data protection
7. [Costs & Scaling Strategy](doc_map/07-costs-scaling.md) — Cost optimization phases, scaling approach
8. [Operations Runbook](doc_map/08-operations-runbook.md) — Monitoring, alerting, incident response, disaster recovery
9. [GCP Alternative](doc_map/09-gcp-alternative.md) — GCP architecture using GKE, Cloud SQL, and Cloud Armor
