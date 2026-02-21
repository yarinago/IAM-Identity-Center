# Set account-wide variables. These are automatically pulled in to configure the remote state bucket in the root
# terragrunt.hcl configuration.
locals {
  account_name   = "ENTER_ACCOUNT_NAME"
  aws_account_id = "ENTER_ROOT_ACCOUNT_ID"
  aws_profile    = "ENTER_AWS_PROFILE"

  zone_name      = "ENTER_DOMAIN"

  # Optional cross-account IRSA configuration for automation.
  # Uncomment and set these only if you manage this account from another account via web identity.
  #cross_account_role_arn = "arn:aws:iam::ENTER_PROD_ACCOUNT_ID:role/ENTER_CROSS_ACCOUNT_ROLE_NAME"
  #cross_account_external_id = "ENTER_CROSS_ACCOUNT_EXTERNAL_ID"
}