locals {
  # Automatically load environment-level variables
  environment_vars = read_terragrunt_config(find_in_parent_folders("env.hcl"))
  account_vars = read_terragrunt_config(find_in_parent_folders("account.hcl"))
  region_vars = read_terragrunt_config(find_in_parent_folders("region.hcl"))

  # Extract out common variables for reuse
  env = local.environment_vars.locals.environment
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
  permission_sets = {
    AdministratorAccess = {
      description          = "Provides AWS full access permissions."
      session_duration     = "PT12H"
      aws_managed_policies = ["arn:aws:iam::aws:policy/AdministratorAccess"]
      tags                 = { ManagedBy = "Terraform" }
    }
    ReadOnlyAccess = {
      description          = "Provides read-only access to AWS services and resources."
      session_duration     = "PT12H"
      aws_managed_policies = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
      tags                 = { ManagedBy = "Terraform" }
    }
    SecretsManagerFullAccess = {
      description          = "Provides full access to AWS Secrets Manager."
      session_duration     = "PT12H"
      aws_managed_policies = ["arn:aws:iam::aws:policy/SecretsManagerReadWrite"]
      tags                 = { ManagedBy = "Terraform" }
    }
    LimitedAccess = {
      description          = "Provides read-only access to all AWS services, plus full access to Secrets Manager and S3."
      session_duration     = "PT12H"
      aws_managed_policies = [
        "arn:aws:iam::aws:policy/ReadOnlyAccess",
        "arn:aws:iam::aws:policy/SecretsManagerReadWrite",
        "arn:aws:iam::aws:policy/AmazonS3FullAccess"
      ]
      tags                 = { ManagedBy = "Terraform" }
    }
  }
}
