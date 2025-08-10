# 08 — Operations Runbook

## Overview

This runbook serves as the operational guide for managing Innovate Inc.’s cloud infrastructure and Kubernetes workloads.  
It covers:
- Monitoring & alerting setup
- Incident response processes
- Backup & restore verification
- Disaster recovery (DR) procedures
- Routine operational tasks

---

## Monitoring

### Kubernetes
- **Prometheus (kube-prometheus-stack)**:
  - Collect metrics from cluster, nodes, pods, and application endpoints
  - ServiceMonitors for workloads
- **Grafana Dashboards**:
  - Auto-loaded from ConfigMaps/Secrets via Grafana sidecar
  - Organized per team and environment
- **Alertmanager**:
  - Route alerts based on severity and team ownership
  - Send alerts to Slack, email, PagerDuty

### AWS Services
- **CloudWatch Metrics & Logs**:
  - EKS control plane logs
  - ALB/NLB access logs (S3 + Athena for queries)
  - Aurora performance metrics
- **CloudWatch Alarms**:
  - CPU/memory usage thresholds
  - NAT Gateway egress cost anomalies

---

## Alerting

### Severity Levels
| Level | Response Target | Description |
|-------|----------------|-------------|
| P1    | 15 min          | Production outage, data loss risk |
| P2    | 1 hour          | Major functionality degradation |
| P3    | 4 hours         | Minor service degradation |
| P4    | Next business day | Non-critical issue |

### Escalation
1. Alert triggers in Alertmanager
2. Notification sent to on-call Slack channel and PagerDuty
3. Incident Commander assigned
4. Communication updates in #incident channel

---

## Incident Response

1. **Detection** — Alerts, user reports, monitoring dashboards
2. **Triage** — Assign severity, gather context
3. **Containment** — Isolate affected workloads/accounts
4. **Eradication** — Apply patches, roll back releases, restore services
5. **Recovery** — Validate service health, remove mitigations
6. **Post-Mortem**:
   - Root cause analysis
   - Action items with owners
   - Documentation update in Confluence or GitOps repo

---

## Backup & Restore

### Kubernetes Resources
- **Velero**:
  - Daily backup of all namespaces to S3
  - Exclude temporary/ephemeral workloads
- **Restore Drills**:
  - Quarterly namespace restore test in staging

### Database
- Aurora automated backups + PITR
- Weekly manual snapshot before schema changes
- Quarterly restore tests to verify DR readiness

### S3 Buckets
- Versioning enabled
- Lifecycle rules to move older versions to Glacier

---

## Disaster Recovery (DR)

### Objectives
- **RTO** (Recovery Time Objective): ≤ 1 hour for critical workloads
- **RPO** (Recovery Point Objective): ≤ 5 minutes for databases

### DR Steps
1. Failover to standby in another AZ/region
2. Update DNS via Route 53 failover records
3. Argo CD sync GitOps repo to DR cluster
4. Validate services and notify stakeholders

---

## Routine Operational Tasks

| Task | Frequency |
|------|-----------|
| Review open alerts and silences | Daily |
| Check Argo CD sync status | Daily |
| Verify Velero backup success | Daily |
| AWS Cost Explorer review | Weekly |
| Update Helm charts in GitOps repo | Weekly |
| Test application failover (staging) | Monthly |
| Database restore drill | Quarterly |
| Kubernetes upgrade (minor version) | Quarterly |

---

## GCP Alternative

- Replace CloudWatch with **Cloud Monitoring & Logging**
- Use **GKE Backup for GKE** instead of Velero
- Failover with **Cloud DNS** policy-based routing
- Monitor budgets and costs with **Cloud Billing Budgets**
