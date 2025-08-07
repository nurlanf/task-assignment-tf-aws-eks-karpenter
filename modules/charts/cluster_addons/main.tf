module "karpenter" {
  count            = var.karpenter_enabled ? 1 : 0
  source           = "./karpenter"
  replica_count    = var.karpenter_replica_count
  namespace        = var.karpenter_namespace
  cluster_name     = var.cluster_name
  cluster_endpoint = var.cluster_endpoint
  tolerations      = var.karpenter_tolerations
  node_selector    = var.karpenter_node_selector
}
