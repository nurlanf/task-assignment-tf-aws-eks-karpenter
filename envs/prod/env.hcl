locals {
# Global common variables
  account_name   = "prod"
  aws_account_id = "987655421345"
  aws_region     = "eu-west-1"
  aws_profile    = "prod"
  azs            = ["eu-west-1a", "eu-west-1b"]
  environment    = "prod"
  common_tags    = {
    Environment = local.environment
    ManagedBy   = "Terraform"
    Project     = "task-assignment"
  }

# Global VPC variables
  vpc = {
    azs                  = local.azs
    cidr                 = "10.40.0.0/16"
    name                 = "vpc-${local.environment}"
    private_subnets      = ["10.40.10.0/23", "10.40.12.0/23"]
    public_subnets       = ["10.40.20.0/23", "10.40.22.0/23"]
    enable_nat_gateway   = true
    private_subnet_tags = {
      "Name"                            = "${local.environment}-private-eks",
      "kubernetes.io/role/internal-elb" = "1",
      "karpenter.sh/discovery"          = "${local.environment}-eks",
      "facing"                          = "private",
    }
    public_subnet_tags = {
      "Name"                   = "${local.environment}-public-eks",
      "kubernetes.io/role/elb" = "1",
    }
    tags = merge(local.common_tags)
  }

# Global EKS variables
  system_node_tolerations = {
    key = "system-node"
    value = "true"
    effect = "NO_SCHEDULE"
  }

  system_node_selectors = {
    "system-node" = "true"
  }

  eks = {
    cluster_name                           = "${local.environment}-eks"
    cluster_version                      = "1.33"
    cluster_endpoint_public_access       = true
    cluster_endpoint_public_access_cidrs = ["0.0.0.0/0"]
    tags                                 = local.common_tags
    
    cluster_addons = {
      coredns = {
        addon_version = "v1.12.2-eksbuild.4"
        configuration_values = jsonencode({
          tolerations = local.system_node_tolerations
        })
      }
      
      kube-proxy = {
        addon_version = "v1.33.0-eksbuild.2"
      }
      
      vpc-cni = {
        addon_version = "v1.20.0-eksbuild.1"
      }
      
      metrics-server = {
        addon_version = "v0.8.0-eksbuild.1"
        configuration_values = jsonencode({
          tolerations = local.system_node_tolerations
          nodeSelector = local.system_node_selectors
        })
      }
    }
  
    eks_managed_node_group_defaults = {
      instance_types = ["c5.xlarge"]
      block_device_mappings = {
        xvda = {
          device_name = "/dev/xvda"
          ebs = {
            volume_size           = 50
            volume_type           = "gp3"
            encrypted             = true
            delete_on_termination = true
          }
        }
      }
      iam_role_additional_policies = {
        AmazonEBSCSIDriverPolicy     = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
        AmazonSSMManagedInstanceCore = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
      }
    }
  
    eks_managed_node_groups = {
      system-node = {
        desired_size   = 3
        min_size       = 1
        max_size       = 3
        instance_types = ["c5.xlarge"]
        labels = {
          "system-node" = "true"
        }
        taints = {
          "system-node" = {
            key = "system-node"
            value = "true"
            effect = "NO_SCHEDULE"
          }
        }
      }
    }
  
    # https://docs.aws.amazon.com/eks/latest/userguide/access-policy-permissions.html
    access_entries = {
      admin_sso = {
        kubernetes_groups = []
        principal_arn     = "arn:aws:iam::${local.aws_account_id}:role/admin_sso"
        policy_associations = {
          read_write = {
            policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
            access_scope = {
              type = "cluster"
            }
          }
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
      "karpenter.sh/discovery" = "${local.environment}-eks"
     }
    )
   }
}
