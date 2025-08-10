# Terraform&Terragrunt IaC code files

## Requirements

- [`aws-cli`](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html)
- [`kubectl`](https://docs.aws.amazon.com/eks/latest/userguide/install-kubectl.html)
- [`terraform`](https://learn.hashicorp.com/tutorials/terraform/install-cli)
- [`terragrunt`](https://terragrunt.gruntwork.io/docs/getting-started/install/)

## Guide

**Note:** Before starting all deployment, default region must be defined and aws cli must be configured to the appropriate account with the valid permissions.

```bash
$ export AWS_DEFAULT_REGION=us-east-1
$ export AWS_ACCESS_KEY_ID=""
$ export AWS_SECRET_ACCESS_KEY=""
$ export AWS_SESSION_TOKEN=""
```

### The code structure look like as following
```
.
├── README.md  -----------------------------> # Project overview, setup instructions, and usage guide
├── root.hcl   ------------------------------> # Root Terragrunt configuration (global settings, backend, provider defaults)
├── envs       ------------------------------> # Environment-specific infrastructure definitions
│   ├── dev    ------------------------------> # Development environment configuration
│   │   ├── env.hcl -------------------------> # Environment variables and settings for dev
│   │   ├── eks -----------------------------> # EKS-related infrastructure for dev
│   │   │   ├── cluster ---------------------> # EKS cluster base configuration
│   │   │   │   └── terragrunt.hcl ----------> # Terragrunt config to deploy the EKS cluster
│   │   │   ├── cluster_addons --------------> # Additional components for EKS (e.g., Karpenter, metrics, ingress)
│   │   │   │   └── terragrunt.hcl ----------> # Terragrunt config to deploy cluster addons
│   │   │   └── providers.hcl ---------------> # Provider settings specific to EKS resources
│   │   └── vpc -----------------------------> # Networking layer for dev environment
│   │       └── terragrunt.hcl --------------> # Terragrunt config to deploy VPC
│   └── prod   ------------------------------>
│       ├── env.hcl ------------------------->
│       ├── eks ----------------------------->
│       │   ├── cluster --------------------->
│       │   │   └── terragrunt.hcl ---------->
│       │   ├── cluster_addons -------------->
│       │   │   └── terragrunt.hcl ---------->
│       │   └── providers.hcl --------------->
│       └── vpc ----------------------------->
│           └── terragrunt.hcl -------------->
├── modules    ------------------------------> # Reusable Terraform modules
│   └── charts ------------------------------> # Helm chart-based infrastructure modules
│       └── cluster_addons ------------------> # EKS addons deployment logic
│           ├── main.tf ---------------------> #
│           ├── variables.tf ----------------> #
│           ├── versions.tf -----------------> #
│           ├── karpenter -------------------> #
│           │   ├── locals.tf ---------------> #
│           │   ├── main.tf -----------------> #
│           │   ├── variables.tf ------------> #
│           │   ├── versions.tf -------------> #
│           │   └── yamls -------------------> # Karpenter Kubernetes manifest files
│           │       ├── ec2nodeclass.yaml ---> # Node class configuration for Karpenter
│           │       ├── nodepool.yaml -------> # Node pool configuration for Karpenter
│           │       └── values.yaml ---------> # Helm values for Karpenter chart
```

#### To deploy IaC files you have to change your directory to the relevant environment's directory

```bash
$ cd envs/dev/
```

#### Run the terragrunt appropriate commands like in terraform

```bash
$ terragrunt run-all init
```

#### After the `init` command in the same directory run the next command

```bash
$ terragrunt run-all plan
```

#### After the `plan` command in the same directory run the next command

```bash
$ terragrunt run-all apply
```

## Example Workloads for Developers

Karpenter in this setup automatically provisions AWS EC2 instances based on workload requirements.
The NodePool configuration (see modules/charts/cluster_addons/karpenter/yamls/nodepool.yaml) defines constraints for instance families, sizes, capacity types, and supported architectures (amd64 and arm64).

When developers deploy workloads with specific node selectors or affinity rules, Karpenter will:
- Detect the scheduling requirements
- Launch the appropriate EC2 instance type (from allowed families such as m8g, c8g, r8g for Graviton ARM64 or their AMD64 equivalents)
- Automatically scale nodes up or down depending on workload demand

This allows you to cost-optimize and test on multiple architectures without pre-provisioning nodes.


### Example:
Deploy an ARM64-based application to test on AWS Graviton nodes:

```
apiVersion: apps/v1
kind: Deployment
metadata:
  name: arm64-app
spec:
  replicas: 2
  template:
    metadata:
      labels:
        app: arm64-app
    spec:
      nodeSelector:
        kubernetes.io/arch: arm64
      containers:
      - name: app
        image: arm64v8/nginx:latest
```
Deploy an AMD64-based application to run on standard Intel/AMD nodes:
```
apiVersion: apps/v1
kind: Deployment
metadata:
  name: amd64-app
spec:
  replicas: 2
  template:
    metadata:
      labels:
        app: amd64-app
    spec:
      nodeSelector:
        kubernetes.io/arch: amd64
      containers:
      - name: app
        image: nginx:latest
```
### Tips for developers:
- Always use nodeSelector or nodeAffinity to ensure workloads land on the right architecture.
- Karpenter will create nodes only when needed, so the first pod schedule may take ~1–2 minutes as the EC2 instance launches.
- For mixed-architecture testing, you can deploy both amd64 and arm64 workloads in the same cluster — Karpenter will handle scaling each type independently.
- If you require Spot instances for cost savings or On-Demand for stability, you can set:

```
nodeSelector:
   karpenter.sh/capacity-type: spot
```
or
```
nodeSelector:
   karpenter.sh/capacity-type: on-demand
```
For more labels please see https://karpenter.sh/v0.32/concepts/scheduling/#well-known-labels