# Include the root `terragrunt.hcl`
include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "tfr:///terraform-aws-modules/vpc/aws?version=6.0.1"
}

locals {
  environment_vars  = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  vpc               = local.environment_vars.locals.vpc
}

inputs = merge(local.vpc)
