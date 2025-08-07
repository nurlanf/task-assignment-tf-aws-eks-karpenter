# Common
variable "cluster_name" {
  description = "The name of the cluster"
  type        = string
}

variable "cluster_endpoint" {
  type        = string
  description = "EKS cluster endpoint"
}

variable "region" {
  description = "The region to host the cluster in"
  type        = string
}

# Karpenter
variable "karpenter_enabled" {
  type        = bool
  default     = false
  description = "Whether to install karpenter"
}

variable "karpenter_namespace" {
  type    = string
  default = "kube-system"
}

variable "karpenter_replica_count" {
  type        = number
  description = "Number of Karpenter replicas"
  default     = 2
}
variable "karpenter_tolerations" {
  type = list(object({
    key    = string
    value  = string
    effect = string
  }))
  description = "Tolerations for Karpenter deployment"
}
variable "karpenter_node_selector" {
  type        = map(string)
  description = "Node selector for Karpenter deployment"
}
