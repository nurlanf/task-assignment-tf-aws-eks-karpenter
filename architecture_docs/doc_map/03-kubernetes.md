# 03 — Compute Platform (Kubernetes)

## Overview

Innovate Inc. will leverage a **managed Kubernetes service** for scalability, reliability, and operational efficiency.  
The preferred platform is **Amazon EKS**, with an alternative design for **Google Kubernetes Engine (GKE)**.

Our design prioritizes:
- **Multi-AZ high availability**
- **Right-sized node groups with cost optimization**
- **Automated scaling with Karpenter**
- **GitOps-first delivery model** to reduce operational overhead and costs

---

## EKS Cluster Design

### Cluster per Environment
- One EKS cluster per environment (`dev`, `stage`, `prod`)
- Each cluster deployed in its own AWS account/VPC

### Node Groups
- **On-Demand Node Group** — For baseline workloads and system add-ons
- **Spot Node Group(s)** — Managed by **Karpenter** for burstable, stateless workloads
- **Instance Families** — Primarily Graviton (`m7g/m6g`, `c7g/c6g`) for cost/performance; fallback to x86 for incompatible workloads

### Scaling Strategy
- **Karpenter** for dynamic node provisioning driven by pod scheduling requirements
- **Horizontal Pod Autoscaler (HPA)** for workload scaling (CPU, memory, and custom metrics)
- **Vertical Pod Autoscaler (VPA)** in recommendation mode for right-sizing

---

## Ingress & Traffic Management
- **AWS Load Balancer Controller** for ALB (HTTP/HTTPS) and NLB (TCP/gRPC if needed)
- **CloudFront** in front of ALB for SPA hosting + caching
- **AWS WAF** integrated with ALB/CloudFront for security filtering

---

## Core Add-ons Delivered via Terraform/Terragrunt

Deployed first to ensure cluster readiness:

- **Karpenter** — Automated cluster scaling
- **Argo CD** — GitOps controller (bootstrapped with Terraform)
- **AWS Load Balancer Controller** — Ingress and service integration
- **ExternalDNS** — DNS automation with Route 53
- **External Secrets Operator** — Sync secrets from Secrets Manager/SSM

> Rationale: Terraform guarantees ordering and lifecycle for foundational services, avoiding circular dependencies with GitOps.

---

## Application & Add-on Delivery Model (GitOps)

We follow a **single source of truth** approach with **Argo CD’s App of Apps** pattern:

- Terraform/Terragrunt bootstraps **Argo CD** and core components.
- An **App of Apps** in Argo CD references a GitOps repository containing:
  - Third-party add-ons (e.g., **kube-prometheus-stack**)
  - Application workloads (API, SPA, jobs)
- All changes to workloads/add-ons are Git-driven; Argo CD reconciles automatically.
- This avoids running CI/CD runners with cluster permissions and reduces costs.

---

## CI/CD Workflow

1. **Infrastructure (Terragrunt/Terraform)**
   - Changes to VPC/EKS/core add-ons trigger a Terraform pipeline.
   - Outputs kubeconfig and bootstrap manifests for Argo CD as needed.

2. **Applications & Add-ons (GitOps via Argo CD)**
   - Developers update Helm values/manifests in the GitOps repo.
   - Argo CD syncs those changes to the cluster (no direct kubectl in CI).

---

## Namespace & Multi-Tenancy

- Namespaces:
  - `core` — Terraform-installed core components
  - `infra` — Argo CD and GitOps apps
  - `observability` — Prometheus, Grafana, exporters, alertmanager
  - `apps` — Application workloads
  - `data` — Stateful workloads (e.g., operators, PVCs)
- Apply **ResourceQuotas**, **LimitRanges**, and **Pod Security** (baseline/restricted).

---

## Observability (kube-prometheus-stack)

Innovate Inc. will use the **kube-prometheus-stack Helm chart** to deploy and manage:
- **Prometheus** (server + alerting rules + recording rules)
- **Alertmanager** (routing, silences, receivers)
- **Grafana** (dashboards, datasources, alerts)
- **Exporters** (node, kube-state-metrics, cAdvisor scraping via ServiceMonitors/PodMonitors)

### Management Approach
- **Self-managed Grafana & Prometheus** within the cluster.
- Deployed via Argo CD (Helm chart) in the `observability` namespace.
- **ServiceMonitor/PodMonitor CRDs** used to scrape app metrics cleanly.
- **Recording rules & alerts** managed as code in the GitOps repo.

### Grafana Sidecar Automation (Dashboards, Datasources, Alerts)
Use Grafana’s sidecar containers (enabled by kube-prometheus-stack) to automatically load content from Kubernetes objects:

- **Dashboards**:  
  - Store JSON dashboards in Git under a designated directory.  
  - Argo CD syncs them as **ConfigMaps** (or Secrets) with labels, e.g.:
    - `grafana_dashboard: "1"` or `dashboards: "grafana"`
  - The **grafana-dashboard** sidecar watches the namespace and loads/updates dashboards on change.

- **Datasources**:  
  - Provision via ConfigMaps/Secrets labeled for the **grafana-datasources** sidecar (e.g., `grafana_datasource: "1"`).
  - Keep Prometheus as the default datasource; add Loki/Tempo later if adopted.

- **Grafana Unified Alerting**:  
  - Store alert rule files (JSON/YAML) in Git.  
  - Render them as ConfigMaps with a label the sidecar watches (e.g., `grafana_alert: "1"`).  
  - Sidecar imports rules; alert routing configured within Grafana or bridged to Alertmanager if desired.

### Alerting Strategy
- Start with kube-prometheus-stack default alerts, then add:
  - **SLO-based** alerts (latency, error rate)
  - **Capacity** (CPU/memory saturation, pod pending, OOMKills)
  - **Infra** (node not ready, disk pressure, API server issues)
- Wire **Alertmanager** to Slack/Email/PagerDuty according to severity.
- Use **silences** during maintenance windows; store notification templates in Git.

### Multi-Environment Values
- Parameterize Helm values per environment (retention, scrape intervals, replica counts).
- Typical production differences:
  - Higher Prometheus retention (e.g., 15–30 days)
  - More replicas for Grafana/Alertmanager if required
  - Additional ServiceMonitors for prod-only components

---

## GCP Alternative

If using GCP:
- Replace EKS with **GKE Standard**
- Ingress via **GKE Ingress + Cloud Load Balancing**
- DNS via **Cloud DNS** (ExternalDNS still supported)
- Secrets via **Secret Manager** + External Secrets Operator
- **Cloud Armor** replaces AWS WAF
- **kube-prometheus-stack** remains the same (Grafana sidecars + Argo CD GitOps)
