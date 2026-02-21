locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  # Extract out common variables for reuse
  env = local.environment_vars.locals.environment
  
  # AWS Account IDs
  dev_account_id  = "ENTER_DEV_ACCOUNT_ID"
  root_account_id = "ENTER_ROOT_ACCOUNT_ID"
  prod_account_id = "ENTER_PROD_ACCOUNT_ID"
  
  # All users list for existing_sso_users lookup
  all_users = [
    "ENTER_EMAIL_1",
    "ENTER_EMAIL_2",
    "ENTER_EMAIL_3",
    "ENTER_EMAIL_4",
    "ENTER_EMAIL_5",
    "ENTER_EMAIL_6"
  ]
  
  # =============================================================================
  # ACCOUNT ASSIGNMENTS
  # - user-1, user-2, user-3: Admin access to Root, Dev, and Prod
  # - user-4, user-5, user-6: Admin access to Dev and Prod
  # =============================================================================
  account_assignments = {
    user-1 = {
      principal_name  = local.all_users[0]
      principal_type  = "USER"
      principal_idp   = "EXTERNAL"
      permission_sets = ["AdministratorAccess"]
      account_ids     = [local.root_account_id, local.dev_account_id, local.prod_account_id]
    }

    user-2 = {
      principal_name  = local.all_users[1]
      principal_type  = "USER"
      principal_idp   = "EXTERNAL"
      permission_sets = ["AdministratorAccess"]
      account_ids     = [local.root_account_id, local.dev_account_id, local.prod_account_id]
    }

    user-3 = {
      principal_name  = local.all_users[2]
      principal_type  = "USER"
      principal_idp   = "EXTERNAL"
      permission_sets = ["AdministratorAccess"]
      account_ids     = [local.root_account_id, local.dev_account_id, local.prod_account_id]
    }

    user-4 = {
      principal_name  = local.all_users[3]
      principal_type  = "USER"
      principal_idp   = "EXTERNAL"
      permission_sets = ["AdministratorAccess"]
      account_ids     = [local.dev_account_id, local.prod_account_id]
    }

    user-5 = {
      principal_name  = local.all_users[4]
      principal_type  = "USER"
      principal_idp   = "EXTERNAL"
      permission_sets = ["AdministratorAccess"]
      account_ids     = [local.dev_account_id, local.prod_account_id]
    }

    user-6 = {
      principal_name  = local.all_users[5]
      principal_type  = "USER"
      principal_idp   = "EXTERNAL"
      permission_sets = ["AdministratorAccess"]
      account_ids     = [local.dev_account_id, local.prod_account_id]
    }
  }
}

# Terragrunt will copy the Terraform configurations specified by the source parameter, along with any files in the
# working directory, into a temporary folder, and execute your Terraform commands in that folder.
terraform {
  source = "git::https://github.com/aws-ia/terraform-aws-iam-identity-center.git//?ref=v1.0.4"
}

# Include all settings from the root terragrunt.hcl file
include {
  path = find_in_parent_folders()
}

inputs = {
  # Permission sets already created in the permission-sets module
  existing_permission_sets = {
    AdministratorAccess = {
      permission_set_name = "AdministratorAccess"
    }
    ReadOnlyAccess = {
      permission_set_name = "ReadOnlyAccess"
    }
    SecretsManagerFullAccess = {
      permission_set_name = "SecretsManagerFullAccess"
    }
    LimitedAccess = {
      permission_set_name = "LimitedAccess"
    }
  }
  
  # Users synced from external IdP via SCIM
  existing_sso_users = {
    for user_email in local.all_users : user_email => {
      user_name        = user_email
      group_membership = []
    }
  }
  
  # Account assignments
  account_assignments = local.account_assignments
}
