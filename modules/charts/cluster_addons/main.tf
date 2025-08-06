module "karpenter" {
  count            = var.karpenter_enabled ? 1 : 0
  source           = "./karpenter"
  namespace        = var.karpenter_namespace
  cluster_name     = var.cluster_name
  cluster_endpoint = var.cluster_endpoint
}
