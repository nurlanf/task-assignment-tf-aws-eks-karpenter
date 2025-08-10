# 05 — Database (PostgreSQL)

## Overview

Innovate Inc. requires a **scalable, highly available, and secure** relational database to support the backend REST API.  
The primary choice is **Amazon Aurora PostgreSQL Serverless v2** (Multi-AZ) due to:
- On-demand scaling to match traffic patterns
- Built-in high availability across Availability Zones
- Managed backups and automated failover
- Lower operational overhead compared to self-managed PostgreSQL on EC2/EKS

For more details visit the link https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/aurora-serverless-v2.html

---

## AWS Deployment

### Service Choice
- **Aurora PostgreSQL Serverless v2 (Multi-AZ)**
  - Automatic scaling between min/max ACUs
  - Pay-per-second billing for compute usage
- **RDS PostgreSQL Multi-AZ** as a fallback for lower cost in early stages

### Networking
- Deploy in **private data subnets** (no public IP)
- Access controlled by **Security Groups** (only EKS API pods can connect)
- Enforce TLS for all database connections

### Storage
- **Aurora** uses SSD-backed storage with auto-scaling capacity
- Automated storage scaling up to 128 TiB

---

## High Availability & Disaster Recovery

### Multi-AZ Resilience
- Aurora Serverless v2 automatically fails over to a standby instance in another AZ
- No manual intervention required for failover

### Backups
- Automated backups with configurable retention (7–35 days)
- **Point-In-Time Recovery (PITR)** enabled
- Backups stored in S3 (encrypted with KMS CMK)

### Cross-Region DR
- Optional **Aurora Global Database** for cross-region replication
- Use for DR readiness and/or global read scaling

---

## Security

- **Encryption at Rest**: AWS KMS CMK
- **Encryption in Transit**: TLS enforced (minimum TLS 1.2)
- **IAM Database Authentication**:
  - Can be enabled for pod-to-DB access without static passwords
  - Otherwise, store DB credentials in **AWS Secrets Manager**
- **Access Control**:
  - Database users with least privilege
  - Separate application and admin roles

---

## Backup & Restore Strategy

1. **Daily Automated Backups** (Aurora native)
2. **Cross-Region Snapshot Copy** weekly
3. **Quarterly Restore Drills**:
   - Restore from a specific PITR timestamp
   - Verify application functionality against restored DB
4. **Manual Snapshots**:
   - Before major schema changes
   - Retain until changes are verified in production

---

## Maintenance & Monitoring

- Apply **minor version upgrades** during planned maintenance windows
- Monitor via:
  - **Amazon CloudWatch Metrics** (CPU, memory, connections, IOPS)
  - **Performance Insights** for slow queries and bottlenecks
- Enable **Enhanced Monitoring** for OS-level metrics

---

## Integration with Terraform & GitOps

### Terraform/Terragrunt
- Provisions Aurora cluster and associated resources:
  - Subnet groups
  - Security groups
  - Parameter groups
  - Secrets Manager entries for credentials
- Outputs database connection details (host, port, secret ARN)

### GitOps Flow
- **Application workloads** reference DB credentials via External Secrets Operator
- Credentials are synced from Secrets Manager to Kubernetes Secrets
- Application deployments in GitOps repo mount secrets as environment variables

---

## Initial Sizing & Cost Optimization

- **Development**: Start with minimal ACU (0.5–1 ACU) and RDS if needed
- **Staging**: Match production topology with smaller ACUs
- **Production**: Right-size min/max ACUs based on load tests
- Use **performance monitoring** to adjust ACUs and avoid overprovisioning

---

## GCP Alternative

- **Cloud SQL for PostgreSQL** (High Availability enabled)
- Private IP connectivity via VPC peering
- Automated backups with PITR
- IAM integration with Cloud SQL Auth Proxy
- Similar GitOps secret syncing via External Secrets Operator
