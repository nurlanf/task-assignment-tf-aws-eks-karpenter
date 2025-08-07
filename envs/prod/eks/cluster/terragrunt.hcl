# Include the root `terragrunt.hcl`
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "tfr:///terraform-aws-modules/eks/aws?version=21.0.7"
}

locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  
  environment      = include.root.locals.environment
  mock_commands    = include.root.locals.mock_commands
  region           = include.root.locals.aws_region
  eks              = local.environment_vars.locals.eks
}

dependency "vpc" {
  config_path = "../../vpc"
  mock_outputs = {
    vpc_id              = "vpc-1234"
    private_subnets_ids = ["subnet-1234", "subnet-5678"]
  }
}

inputs = merge(local.eks, {
  vpc_id     = dependency.vpc.outputs.vpc_id
  subnet_ids = dependency.vpc.outputs.private_subnet_ids
})
