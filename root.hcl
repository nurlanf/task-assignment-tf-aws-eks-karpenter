locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  account_name = local.environment_vars.locals.account_name
  account_id   = local.environment_vars.locals.aws_account_id
  aws_region   = local.environment_vars.locals.aws_region
  environment  = local.environment_vars.locals.environment
  general_name = local.environment_vars.locals.general_name
}

remote_state {
  backend = "s3"
  config = {
    encrypt        = true
    bucket         = "${local.environment}-${local.general_name}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.aws_region
    dynamodb_table = "${local.environment}-${local.general_name}"
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

inputs = merge(
  local.environment_vars.locals
)
