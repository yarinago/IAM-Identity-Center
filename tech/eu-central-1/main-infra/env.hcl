# Set environment-level variables. These values are loaded by root terragrunt.hcl and passed to child modules.
locals {
  environment = "ENTER_ENVIRONMENT_NAME"
  env         = "ENTER_ENVIRONMENT_SHORT_NAME"

  # Optional networking examples:
  # cidr = "172.23.0.0/16"
  # internal_subnets = ["172.23.0.0/19", "172.23.64.0/19"]
  # external_subnets = ["172.23.32.0/19", "172.23.96.0/19"]
  # availability_zones = ["eu-central-1a", "eu-central-1b"]

  # Optional VPN CIDR used by SSO VPN endpoint module:
  # vpn_cidr = "172.27.0.0/22"
}