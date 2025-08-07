module "karpenter" {
  source  = "terraform-aws-modules/eks/aws//modules/karpenter"
  version = "21.0.7"

  cluster_name = var.cluster_name

  namespace       = var.namespace
  service_account = var.serviceaccount

  create_instance_profile         = true
  enable_pod_identity             = true
  create_pod_identity_association = true

  node_iam_role_additional_policies = {
    AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  }
}

resource "helm_release" "karpenter_crd" {
  namespace        = var.namespace
  create_namespace = var.namespace != "kube-system"
  name             = "${var.name}-crd"
  repository       = var.repository
  chart            = "${var.chart_name}-crd"
  version          = var.chart_version
  wait             = true
}

resource "helm_release" "karpenter" {
  namespace        = helm_release.karpenter_crd.namespace
  create_namespace = false
  version          = var.chart_version
  name             = var.name
  repository       = var.repository
  chart            = var.chart_name
  values           = [local.base_values]
  wait             = true

  depends_on = [
    module.karpenter,
  ]
}

resource "kubectl_manifest" "karpenter_node_class" {
  server_side_apply = true
  wait              = true
  yaml_body         = local.ec2_node_class_yaml

  depends_on = [
    helm_release.karpenter,
    helm_release.karpenter_crd,
  ]

  lifecycle {
    precondition {
      condition     = fileexists(local.ec2_node_class_yaml_path)
      error_message = " --> Error: Failed to find '${local.ec2_node_class_yaml_path}'. Exit terraform process."
    }
  }
}

resource "kubectl_manifest" "karpenter_node_pool" {
  server_side_apply = true
  wait              = true
  yaml_body         = local.node_pool_yaml

  lifecycle {
    precondition {
      condition     = fileexists(local.node_pool_yaml_path)
      error_message = " --> Error: Failed to find '${local.node_pool_yaml_path}'. Exit terraform process."
    }
  }

  depends_on = [
    helm_release.karpenter,
    helm_release.karpenter_crd,
  ]
}
