locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))

  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  # Extract out common variables for reuse
  env = local.environment_vars.locals.environment
}

# Terragrunt will copy the Terraform configurations specified by the source parameter, along with any files in the
# working directory, into a temporary folder, and execute your Terraform commands in that folder.
terraform {
  source = "../../../../../../../terraform-aws-modules/vpn/sg-rule"
}

include {
  path = find_in_parent_folders()
}

dependency "vpn" {
  config_path = "../vpn-endpoint"
}

inputs = {
  environment            = local.env
  sg_id                  = dependency.vpn.outputs.security_group_id
}
