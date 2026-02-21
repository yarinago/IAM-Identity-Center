# ---------------------------------------------------------------------------------------------------------------------
# TERRAGRUNT CONFIGURATION
# Terragrunt is a thin wrapper for Terraform that provides extra tools for working with multiple Terraform modules,
# remote state, and locking: https://github.com/gruntwork-io/terragrunt
# ---------------------------------------------------------------------------------------------------------------------

locals {
  # Automatically load account-level variables 
  # Use try() to gracefully handle runs from repository root (CI or local).
  account_vars = try(read_terragrunt_config(find_in_parent_folders("account.hcl")), {locals = {}})

  # Automatically load region-level variables
  # Use try() to gracefully handle when running from root directory
  region_vars = try(read_terragrunt_config(find_in_parent_folders("region.hcl")), {locals = {}})

  # Automatically load environment-level variables
  # Use try() to make env.hcl optional - it only exists in specific environment directories
  environment_vars = try(read_terragrunt_config(find_in_parent_folders("env.hcl")), {locals = {}})

  # Check if we're running from the root directory (no account.hcl found)
  # This file is meant to be included by child modules, not run directly
  is_root_level = length(keys(local.account_vars.locals)) == 0

  # Extract the variables we need for easy access
  # Use try() with defaults for when running at root level
  account_name = try(local.account_vars.locals.account_name, "")
  account_id   = try(local.account_vars.locals.aws_account_id, "")
  aws_profile  = get_env("AWS_PROFILE", try(local.account_vars.locals.aws_profile, ""))
  aws_region   = try(local.region_vars.locals.aws_region, "")
  
  # Optional cross-account role assumption for a target account
  # Use when automation runs in one account and manages another account
  # Prerequisite: configure web-identity/OIDC trust in the target account first.
  # Example path for your OIDC setup module: <target-account>/<region>/<env>/apps-resources/ENTER_CROSS_ACCOUNT_ROLE_NAME/oidc-provider/
  # Without this, web identity token authentication will fail with "No OpenIDConnect provider found".
  cross_account_role_arn    = try(local.account_vars.locals.cross_account_role_arn, "")
  cross_account_external_id = try(local.account_vars.locals.cross_account_external_id, "")
  
  # Determine if cross-account access should be used for this account
  is_prod_account = local.account_name == "ENTER_PROD_ACCOUNT_NAME"
  
  # Check if web identity credentials are available in the environment
  has_web_identity = get_env("AWS_WEB_IDENTITY_TOKEN_FILE", "") != ""
  
  # Use cross-account only when target account, web identity, and role ARN are all present
  use_cross_account = local.is_prod_account && local.has_web_identity && local.cross_account_role_arn != ""
  
  # AWS provider content for cross-account access via web identity
  provider_cross_account = <<EOF
provider "aws" {
  region = "${local.aws_region}"
  allowed_account_ids = ["${local.account_id}"]
  
  assume_role_with_web_identity {
    role_arn                = "${local.cross_account_role_arn}"
    session_name            = "ENTER_CROSS_ACCOUNT_ROLE_NAME"
    web_identity_token_file = "/var/run/secrets/eks.amazonaws.com/serviceaccount/token"
  }
}
EOF

  # Provider content for same-account access (normal)
  provider_same_account = <<EOF
provider "aws" {
  region = "${local.aws_region}"
  allowed_account_ids = ["${local.account_id}"]
}
EOF
}

# Skip execution if running from the root directory
# This terragrunt.hcl is meant to be included by child modules, not executed directly
skip = local.is_root_level

# Cross-account role assumption is handled via:
# 1. AWS provider's assume_role_with_web_identity (for Terraform operations)
# 2. S3 backend uses default AWS credentials chain (which includes web identity tokens)
# Note: Terragrunt's S3 backend doesn't support assume_role_with_web_identity directly,
# but it will use the AWS SDK's default credential provider chain which includes web identity tokens.
# The AWS provider configured below will handle the role assumption for Terraform operations.

# Generate an AWS provider block with assume_role for cross-account access
generate "provider" {
  path      = "provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = local.use_cross_account ? local.provider_cross_account : local.provider_same_account
}

# Configure Terragrunt to use S3 backend
# Note: For cross-account access, the backend will use the AWS SDK's default credential chain
# which includes web identity tokens. The backend doesn't need explicit assume_role_with_web_identity
# because it will inherit credentials from the environment (AWS_WEB_IDENTITY_TOKEN_FILE, AWS_ROLE_ARN).
# However, for the S3 backend to work with cross-account, we need to ensure the cross-account role
# has permissions to access the S3 bucket and DynamoDB table in the prod account.
remote_state {
  backend = "s3"

  config = {
    encrypt        = true
    bucket         = "${get_env("TG_BUCKET_PREFIX", "")}terraform-state-${local.account_name}-${local.aws_region}-${local.account_id}"
    key            = "${path_relative_to_include()}/terraform.tfstate"
    region         = local.aws_region
    dynamodb_table = "terraform-locks"
    skip_region_validation = true
    # For cross-account: The backend will use credentials from the AWS provider's assume_role_with_web_identity
    # via the AWS SDK's default credential chain. We set AWS_ROLE_ARN in the environment to point to
    # the cross-account role, and the web identity token will be used automatically.
  }
  
  generate = {
    path      = "backend.tf"
    if_exists = "overwrite_terragrunt"
  }
}

# ---------------------------------------------------------------------------------------------------------------------
# GLOBAL PARAMETERS
# These variables apply to all configurations in this subfolder. These are automatically merged into the child
# `terragrunt.hcl` config via the include block.
# ---------------------------------------------------------------------------------------------------------------------

# Configure root level variables that all resources can inherit. This is especially helpful with multi-account configs
# where terraform_remote_state data sources are placed directly into the modules.
inputs = merge(
  local.account_vars.locals,
  local.region_vars.locals,
  local.environment_vars.locals,
)

