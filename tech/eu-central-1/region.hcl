# Set region-level variables. These values are loaded by root terragrunt.hcl and passed to child modules.
locals {
  aws_region        = "ENTER_AWS_REGION"
  region_name       = "ENTER_REGION_NAME"
  region_short_name = "ENTER_REGION_SHORT_NAME"
}