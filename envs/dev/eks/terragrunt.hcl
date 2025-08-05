# Include the root `terragrunt.hcl`
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "tfr:///terraform-aws-modules/eks/aws?version=21.0.7"
}

locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  env              = local.environment_vars.locals.environment
  general_name     = local.environment_vars.locals.general_name
  mock_commands    = local.environment_vars.locals.mock_commands
  region           = local.environment_vars.locals.aws_region
  eks              = local.environment_vars.locals.eks
}

dependency "vpc" {
  config_path = "../vpc"
}

inputs = merge(local.eks, {
  vpc_id     = dependency.vpc.outputs.vpc_id
  subnet_ids = dependency.vpc.outputs.private_subnet_ids
})
