locals {
  values_yaml_path         = "${path.module}/yamls/values.yaml"
  ec2_node_class_yaml_path = "${path.module}/yamls/ec2nodeclass.yaml"
  node_pool_yaml_path      = "${path.module}/yamls/nodepool.yaml"

  base_values = templatefile(local.values_yaml_path, {
    release_name         = var.name
    cluster_name         = var.cluster_name
    replica_count        = var.replica_count
    sa_name              = var.serviceaccount
    cluster_endpoint     = var.cluster_endpoint
    karpenter_queue_name = module.karpenter.queue_name
    tolerations          = jsonencode(var.tolerations)
    node_selector        = jsonencode(var.node_selector)
  })

  ec2_node_class_yaml = templatefile(local.ec2_node_class_yaml_path, {
    instance_profile = module.karpenter.instance_profile_name
    cluster_name     = var.cluster_name
  })

  node_pool_yaml = templatefile(local.node_pool_yaml_path, {
    node_class_apiversion = split("/", kubectl_manifest.karpenter_node_class.api_version)[0]
    node_class_kind       = kubectl_manifest.karpenter_node_class.kind
    node_class_name       = kubectl_manifest.karpenter_node_class.name
  })
}
