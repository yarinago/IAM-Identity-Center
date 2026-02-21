# IAM Identity Center Configuration

This directory contains Terraform configurations for managing IAM Identity Center resources in the `root` account.

## Prerequisites

**IMPORTANT:** IAM Identity Center must be enabled in your AWS account before applying these configurations.

### Enabling IAM Identity Center

IAM Identity Center is a global service that needs to be enabled once per AWS account. To enable it:

1. **Via AWS Console:**
   - Navigate to IAM Identity Center in the AWS Console
   - Click "Enable" if it's not already enabled
   - Choose your identity source (Identity Center directory or External identity provider)

2. **Via AWS CLI:**
   ```bash
   # Note: IAM Identity Center is typically enabled through AWS Organizations
   # Check if your account is part of an organization
   aws organizations describe-organization --profile ENTER_AWS_PROFILE
   
   # IAM Identity Center can be enabled from the Organizations console
   ```

Once enabled, the `data.aws_ssoadmin_instances` data source in the Terraform module will be able to detect the instance.

## Directory Structure

- `users/` - IAM Identity Center users configuration
- `groups/` - IAM Identity Center groups configuration (optional)
- `permission-sets/` - Permission sets configuration (optional)
- `account-assignments/` - Account assignments configuration (optional)

## Deployment Order

**IMPORTANT:** Deploy components in this exact order:

1. **Enable IAM Identity Center** (one-time manual step via AWS Console)
   - Navigate to IAM Identity Center -> Enable
   - Choose identity source (Identity Center directory or External identity provider)

2. **Configure External IdP Integration** (one-time manual step)
   - Go to AWS IAM Identity Center -> Settings -> Change identity source
   - Select "External identity provider" -> SAML 2.0
   - Upload your IdP metadata
   - Enable SCIM automatic provisioning (optional, for user sync)

3. **Deploy Users** (skip this step if users are managed by your IdP)
   ```bash
   # Skip this step if users are synced from external IdP via SCIM
   # The users/ directory is kept for future use but is currently empty
   ```

4. **Deploy Permission Sets**
   ```bash
   cd ../permission-sets
   terragrunt apply
   ```

5. **Deploy Account Assignments**
   ```bash
   cd ../account-assignments
   terragrunt apply
   ```
   
   **Configuration:** Edit `account-assignments/terragrunt.hcl` to configure user access:
   - Set `"ENTER_EMAIL_1" = "dev"` for Dev account only
   - Set `"ENTER_EMAIL_2" = "dev+root"` for both Dev and Root accounts

6. **Deploy Groups** (optional - currently empty, deploy if you add groups later)
   ```bash
   cd ../groups
   terragrunt apply
   ```

## Account Assignment Configuration

The account assignments are configured in `account-assignments/terragrunt.hcl`:

```hcl
user_account_access = {
  "ENTER_EMAIL_1" = "dev"        # Dev account only
  "ENTER_EMAIL_2" = "dev+root"   # Dev + Root accounts
}
```

- **"dev"**: User gets AdministratorAccess to Dev account (`ENTER_DEV_ACCOUNT_ID`) only
- **"dev+root"**: User gets AdministratorAccess to both Dev (`ENTER_DEV_ACCOUNT_ID`) and Root (`ENTER_ROOT_ACCOUNT_ID`) accounts
- All users receive full AdministratorAccess permissions (no restrictions)

To add or modify user access:
1. Edit account assignments in `account-assignments/terragrunt.hcl`
2. Run `terragrunt apply` in the `account-assignments/` directory

## Notes

- IAM Identity Center is a global service, but API calls should be made to `us-east-1`
- If using external IdP integration, users must be synced before deploying account assignments
- Account assignments use `principal_idp = "EXTERNAL"` to reference users by email/username
- **Account IDs:**
  - Root account: `ENTER_ROOT_ACCOUNT_ID`
  - Dev account: `ENTER_DEV_ACCOUNT_ID`
  - Prod account: `ENTER_PROD_ACCOUNT_ID`
