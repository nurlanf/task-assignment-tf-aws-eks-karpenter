locals {
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  account_name  = local.environment_vars.locals.account_name
  account_id    = local.environment_vars.locals.aws_account_id
  aws_region    = local.environment_vars.locals.aws_region
  aws_profile   = local.environment_vars.locals.aws_profile
  environment   = local.environment_vars.locals.environment
  mock_commands = ["init", "plan", "validate"]

  # Common tags for all resources
  aws_tags = jsonencode({
    terragrunt_path = path_relative_to_include()
    createdby       = "terraform"
    environment     = "${local.account_name}"
    accountid       = "${local.account_id}"
  })
}

# Generate provider.tf
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite"
  contents  = <<EOF
provider "aws" {
  region  = "${local.aws_region}"
  profile = "${local.aws_profile}"
  default_tags {
    tags = jsondecode(<<INNEREOF
${local.aws_tags}
INNEREOF
)
  }
}
EOF
}

# Configure Terragrunt to automatically store tfstate files in an S3 buckets
remote_state {
  backend = "s3"
  config = {
    encrypt        = true
    profile        = "${local.aws_profile}"
    bucket         = "${local.environment}-terragrunt-state"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.aws_region
    use_lockfile   = true # Use Terraform State Lock functionality https://developer.hashicorp.com/terraform/language/backend/s3#state-locking
  }
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

# Overrides the default minimum supported version of Terragrunt/Terraform https://terragrunt.gruntwork.io/docs/reference/config-blocks-and-attributes/#terraform_version_constraint
terraform_version_constraint  = ">= 1.10.1"
terragrunt_version_constraint = ">= 0.71.2"
