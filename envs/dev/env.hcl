# Set common variables for the environment. This is automatically pulled in in the root terragrunt.hcl configuration to
# feed forward to the child modules.
locals {
# Global common variables
  account_name   = "dev"
  aws_account_id = "123456789012"
  aws_region     = "eu-west-1"
  azs            = ["eu-west-1a", "eu-west-1b"]
  environment    = "dev"
  general_name   = "eks-demo"
  mock_commands  = ["init", "plan", "validate"]
  common_tags    = {
    Environment = local.environment
    ManagedBy   = "Terraform"
    Project     = "task-assignment"
  }

# Global VPC variables
vpc = {
  azs = local.azs
  cidr = "10.30.0.0/16"
  name = "vpc-${local.environment}-${local.general_name}"
  private_subnets = ["10.30.10.0/23", "10.30.12.0/23"]
  public_subnets = ["10.30.20.0/23", "10.30.22.0/23"]
  enable_dns_hostnames = true
  enable_dns_support = true
  reuse_nat_ips = false
  enable_nat_gateway = true
  single_nat_gateway = false
  enable_vpn_gateway = false
  enable_igw = true
  private_subnet_tags = {
    "Name" = "private-${local.general_name}-eks",
    "kubernetes.io/role/internal-elb" = "1",
    "kubernetes.io/cluster/${local.environment}-${local.general_name}" = "owned"
  }
  public_subnet_tags = {
    "Name" = "public-${local.general_name}-eks",
    "kubernetes.io/role/elb" = "1",
    "kubernetes.io/cluster/${local.environment}-${local.general_name}" = "owned"
  }
  tags = merge(local.common_tags)
}

# eks = {
# cluster_name = local.cluster_name

# cluster_version = "1.33"
# cluster_endpoint_public_access = false

# cluster_addons = {
# eks-pod-identity-agent = {
# addon_version = "v1.3.8-eksbuild.2"
# }
# coredns = {
# addon_version = "v1.12.2-eksbuild.4"
# }
# kube-proxy = {
# addon_version = "v1.33.0-eksbuild.2"
# }
# vpc-cni = {
# addon_version = "v1.19.6-eksbuild.7"
# }
# aws-ebs-csi-driver = {
# addon_version = "v1.46.0-eksbuild.1"
# pod_identity_association = [
# {
# namespace = "kube-system"
# service_account = "ebs-csi-controller-sa"
# role_arn = dependency.pod_identities.outputs.wrapper["ebs-csi"].iam_role_arn
# }
# ]
# }
# metrics-server = {
# addon_version = "v0.8.0-eksbuild.1"
# }
# }

# vpc_id = dependency.vpc.outputs.vpc_id
# subnet_ids = dependency.vpc.outputs.private_subnet_ids

# eks_managed_node_group_defaults = {
# instance_types = ["c5.2xlarge"]
# block_device_mappings = {
# xvda = {
# device_name = "/dev/xvda"
# ebs = {
# volume_size = 50
# volume_type = "gp3"
# encrypted = true
# delete_on_termination = true
# }
# }
# }
# iam_role_additional_policies = {
# AmazonEBSCSIDriverPolicy = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
# AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
# }
# iam_role_policy_statements = [
# {
# actions = [
# "ecr:CreateRepository",
# "ecr:BatchImportUpstreamImage",
# "ecr:TagResource"
# ]
# resources = ["*"]
# }
# ]
# }

# eks_managed_node_groups = {
# core-services = {
# desired_size = 3
# min_size = 1
# max_size = 3
# instance_types = ["c5.2xlarge"]
# }
# }

# # https://docs.aws.amazon.com/eks/latest/userguide/access-policy-permissions.html
# access_entries = {
# admin_sso = {
# kubernetes_groups = []
# principal_arn = "arn:aws:iam::${local.account_id}:role/aws-reserved/sso.amazonaws.com/${local.region}/${local.aws_sso_role_names.admin}"
# policy_associations = {
# read_write = {
# policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
# access_scope = {
# type = "cluster"
# }
# }
# }
# }


# }
# }
# }
# }

# cluster_security_group_name = "${local.cluster_name}-sg"
# cluster_security_group_additional_rules = {
# vpn = {
# description = "Rule allowing access from VPN"
# protocol = "tcp"
# from_port = 443
# to_port = 443
# type = "ingress"
# cidr_blocks = local.vpn_cidr_blocks
# }
# }
# node_security_group_additional_rules = {
# ingress_vpc_high_ports = {
# description = "Allow access to high ports from within the VPC"
# protocol = "tcp"
# from_port = 1024
# to_port = 65535
# type = "ingress"
# cidr_blocks = [dependency.vpc.outputs.vpc_cidr]
# }
# }
# node_security_group_tags = {
# "karpenter.sh/discovery" = local.cluster_name
# }
# }

# Global EKS variables
eks = {
  cluster_name                             = "${local.environment}-${local.general_name}"
  cluster_version                          = "1.33"
  enable_cluster_creator_admin_permissions = true
  enable_irsa                              = true
  cloudwatch_log_group_retention_in_days   = 30
  iam_role_name                            = "${local.environment}-${local.general_name}"
  tags                                     = local.common_tags
  cluster_endpoint_public_access           = true
  cluster_endpoint_public_access_cidrs     = ["0.0.0.0/0"] # For demo purposes. Replace with your Public IP.
  
  # VPC Configuration - will be set in terragrunt.hcl
  # vpc_id = dependency.vpc.outputs.vpc_id
  # subnet_ids = dependency.vpc.outputs.private_subnet_ids
  
  cluster_addons = {
    coredns = {
      resolve_conflicts = "OVERWRITE"
      most_recent       = true
    }
    eks-pod-identity-agent = {
      resolve_conflicts = "OVERWRITE"
      most_recent       = true
    }
    kube-proxy = {
      resolve_conflicts = "OVERWRITE"
      most_recent       = true
    }
    vpc-cni = {
      resolve_conflicts    = "OVERWRITE"
      before_compute       = true
      most_recent          = true
      configuration_values = jsonencode({
        env = {
          ENABLE_PREFIX_DELEGATION = "true"
          WARM_PREFIX_TARGET       = "1"
        }
      })
    }
    aws-ebs-csi-driver = {
      resolve_conflicts = "OVERWRITE"
      most_recent       = true
    }
    metrics-server = {
      resolve_conflicts = "OVERWRITE"
      most_recent       = true
    }
  }

  eks_managed_node_groups = {
    karpenter = {
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["m5.large"]
      min_size       = 1
      max_size       = 3
      desired_size   = 1
      labels = {
        role = "karpenter"
      }
      tags = {
        role = "karpenter"
      }
    }
  }

  node_security_group_additional_rules = {
    ingress_self_all = {
      from_port = 0
      to_port   = 0
      protocol  = "-1"
      type      = "ingress"
      self      = true
    }
    ingress_cluster_all = {
      from_port                     = 0
      to_port                       = 0
      protocol                      = "-1"
      type                          = "ingress"
      source_cluster_security_group = true
    }
    egress_all = {
      from_port        = 0
      to_port          = 0
      protocol         = "-1"
      type             = "egress"
      cidr_blocks      = ["0.0.0.0/0"]
      ipv6_cidr_blocks = ["::/0"]
    }
  }

  node_security_group_tags = merge(local.common_tags, {
    "karpenter.sh/discovery" = "${local.environment}-${local.general_name}"
  })
}
