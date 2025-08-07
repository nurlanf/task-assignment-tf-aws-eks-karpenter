variable "name" {
  type        = string
  description = "Name of release"
  default     = "karpenter"
}

variable "namespace" {
  type        = string
  description = "Namespace name to deploy helm release"
  default     = "karpenter"
}

variable "chart_version" {
  type        = string
  description = "Helm chart to release"
  default     = "1.5.0"
}

variable "chart_name" {
  default = "karpenter"
  type    = string
}

variable "repository" {
  default     = "oci://public.ecr.aws/karpenter"
  description = "Karpenter Chart Repository"
  type        = string
}

variable "serviceaccount" {
  type        = string
  description = "Serviceaccount name"
  default     = "karpenter"
}

variable "cluster_name" {
  type        = string
  description = "Name of EKS cluster"
}

variable "cluster_endpoint" {
  type        = string
  description = "EKS cluster OIDC provider ARN"
}

variable "replica_count" {
  type        = number
  description = "Number of Karpenter replicas"
  default     = 1
}

variable "tolerations" {
  type = list(object({
    key    = string
    value  = string
    effect = string
  }))
  description = "Tolerations for Karpenter deployment"
  default = [
    {
      key    = "core-services"
      value  = "true"
      effect = "NoSchedule"
    }
  ]
}

variable "node_selector" {
  type        = map(string)
  description = "Node selector for Karpenter deployment"
  default = {
    "core-services" = "true"
  }
}
