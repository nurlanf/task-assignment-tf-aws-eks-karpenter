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
