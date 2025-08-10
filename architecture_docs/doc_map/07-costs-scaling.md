# 07 — Costs & Scaling Strategy

## Overview

Innovate Inc.’s infrastructure must scale from a **few hundred daily users** to potentially **millions** without runaway costs.  
Our strategy is to **start lean**, add capacity incrementally, and optimize continuously using monitoring and cost analysis.

---

## Cost Principles

1. **Pay for What You Use** — Use serverless or auto-scaling services wherever possible.
2. **Right-Size Resources** — Continuously adjust CPU/memory requests, node sizes, and database ACUs.
3. **Leverage Spot/Preemptible Instances** — Run stateless workloads on discounted capacity.
4. **Use Multi-Stage Environments** — Dev/stage clusters with reduced capacity and cheaper components.
5. **Monitor & Act** — Cost monitoring is active and automated; alerts trigger review before bills spike.

---

## Scaling Phases

### Phase 1 — Early Stage (Few Hundred Daily Users)
- **EKS Nodes**:
  - Minimal on-demand node group (2–3 small Graviton instances)
  - One spot node group for burst workloads
- **Database**:
  - Aurora Serverless v2 with low min ACU (e.g., 0.5–1 ACU)
- **Networking**:
  - Single NAT Gateway per VPC to minimize cost (documented trade-off in AZ redundancy)
  - VPC endpoints for high-traffic AWS services to reduce NAT egress charges
- **Monitoring**:
  - Lower retention in Prometheus (e.g., 7 days)
  - Single replica for Grafana and Alertmanager

### Phase 2 — Growth Stage (Thousands to Tens of Thousands Daily Users)
- **EKS Nodes**:
  - Add additional on-demand nodes for stability
  - Expand spot capacity for stateless workloads
- **Database**:
  - Increase Aurora min/max ACUs
  - Add read replicas for read-heavy traffic
- **Networking**:
  - NAT Gateways in each AZ for resilience
- **Monitoring**:
  - Extend Prometheus retention (e.g., 15–30 days)
  - Scale Grafana and Alertmanager to 2 replicas

### Phase 3 — Large Scale (Millions of Users)
- **EKS Nodes**:
  - Multiple on-demand node groups across instance families for workload segregation
  - Advanced scheduling policies with Karpenter
- **Database**:
  - Aurora Global Database for multi-region availability
  - DR region with read replicas
- **Networking**:
  - Multi-region VPC design with Route 53 failover
  - PrivateLink for SaaS integrations
- **Monitoring**:
  - Sharded Prometheus or remote storage
  - Dedicated monitoring node group

---

## Cost Optimization Tactics

### Compute
- Use **Savings Plans** for baseline on-demand capacity
- Maximize **Spot usage** for non-critical workloads
- Run jobs and batch processing in off-peak hours

### Storage
- Apply S3 lifecycle policies to move logs to Glacier after 30–90 days
- Use EBS gp3 volumes to reduce cost compared to gp2
- Clean up unused ECR images with lifecycle policies

### Networking
- Prefer VPC endpoints over NAT for AWS service access
- Consolidate NAT Gateway usage in low environments
- Use CloudFront caching to reduce origin load and bandwidth cost

### Observability
- Adjust scrape intervals and metric retention based on environment
- Store long-term metrics/logs in cheaper cold storage
- Disable verbose logging in production except during incident troubleshooting

---

## Cost Monitoring & Alerts

- **AWS Budgets**:
  - Set monthly budgets per account/environment
  - Alerts via email/Slack when approaching thresholds
- **Cost Explorer**:
  - Weekly reviews to track top cost drivers
- **Automated Tagging Enforcement**:
  - Ensure every resource has `Environment`, `AppName`, `Owner`, and `CostCenter` tags
- **Forecasting**:
  - Use historical data to project scaling costs

---

## GCP Alternative

- Use **Committed Use Discounts** for baseline workloads
- Preemptible VMs for stateless workloads in GKE
- Cloud Storage lifecycle rules for logs
- VPC Service Controls to avoid egress charges to Google-managed services
- Cloud Billing Budgets and BigQuery cost analysis for insights
