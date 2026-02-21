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
  source = "../../../../../../terraform-aws-modules/vpn//aws-vpn-client"
}

include {
  path = find_in_parent_folders()
}

dependency "vpc" {
  config_path = "../../vpc"
}

# Optional hub/shared VPC dependency used for additional routing.
dependency "hub-vpc" {
  config_path = "ENTER_HUB_VPC_DEPENDENCY_PATH"
}

inputs = {
  organization_name = "ENTER_ORGANIZATION_NAME"
  project-name      = "ENTER_PROJECT_NAME"
  environment       = local.env

  # Network information
  vpc_id            = dependency.vpc.outputs.vpc_id
  subnet_id         = dependency.vpc.outputs.private_subnets[0]
  client_cidr_block = "ENTER_CLIENT_CIDR_BLOCK"

  # VPN config options
  dns_servers                   = ["8.8.8.8", "ENTER_INTERNAL_DNS_IP"]
  split_tunnel                  = "true" # or false
  vpn_inactive_period           = "3600" # seconds
  session_timeout_hours         = "8"
  disconnect_on_session_timeout = false
  logs_retention_in_days        = "7"

  # Example users to create certificates for
  aws-vpn-client-list = ["ENTER_VPN_USER_1", "ENTER_VPN_USER_2"]
  create_s3           = true

  # Add usernames here to revoke generated certificates
  revoked_vpn_users = []

  additional_routes = [
    {
      destination_cidr_block = dependency.hub-vpc.outputs.cidr
      target_vpc_subnet_id   = dependency.vpc.outputs.private_subnets[0]
      description            = "Route to hub/shared VPC"
    }
  ]
}