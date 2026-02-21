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
  source = "git::https://github.com/cloudposse/terraform-aws-ec2-client-vpn.git"
}

include {
  path = find_in_parent_folders()
}

# Generate awsutils provider configuration
generate "awsutils_provider" {
  path      = "awsutils_provider.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
provider "awsutils" {
  region = "${local.region_vars.locals.aws_region}"
  # Profile is intentionally omitted; automation may use role/web-identity credentials.
}
EOF
}

dependency "vpc" {
  config_path = "../../../vpc"
}

# IAM SAML providers are global (not regional), so this can point to another region's module.
dependency "saml" {
  config_path = "ENTER_SAML_DEPENDENCY_PATH"
}

# Optional hub/shared VPC dependency used for additional routing.
dependency "hub-vpc" {
  config_path = "ENTER_HUB_VPC_DEPENDENCY_PATH"
}

# Optional peering dependency retained for topologies that need explicit peering outputs.
dependency "hub-peering" {
  config_path = "ENTER_HUB_PEERING_DEPENDENCY_PATH"
}

inputs = {
  organization_name      = "ENTER_DOMAIN"
  name                   = "ENTER_VPN_SSO_NAME"
  vpc_id                 = dependency.vpc.outputs.vpc_id
  client_cidr            = local.environment_vars.locals.vpn_cidr
  authentication_type    = "federated-authentication"
  associated_subnets     = dependency.vpc.outputs.private_subnets
  server_certificate_arn = dependency.saml.outputs.server_certificate_arn
  saml_provider_arn      = dependency.saml.outputs.aws_iam_saml_provider_arn
  security_group_ids     = [dependency.vpc.outputs.vpc_default_security_group_id]
  log_group_name         = "main-infra/${local.env}/vpn/logs/"
  logging_stream_name    = "connection_logs"
  split_tunnel           = true
  transport_protocol     = "udp"
  port_number            = 443
  session_timeout_hours  = 24
  enable_client_connect  = false
  enable_login_banner    = false
  dns_servers            = ["8.8.8.8"]

  authorization_rules = [
    {
      description          = "Allow all traffic"
      target_network_cidr  = "0.0.0.0/0"
      authorize_all_groups = true
    }
  ]

  additional_routes = [
    {
      destination_cidr_block = dependency.hub-vpc.outputs.cidr
      target_vpc_subnet_id   = dependency.vpc.outputs.private_subnets[0]
      description            = "Route to hub/shared VPC"
    },
    {
      destination_cidr_block = dependency.hub-vpc.outputs.cidr
      target_vpc_subnet_id   = dependency.vpc.outputs.private_subnets[1]
      description            = "Route to hub/shared VPC"
    }
  ]
}