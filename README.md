# ENTER_ORGANIZATION_NAME AWS Infrastructure for Terragrunt

This repository is a sanitized Terragrunt/Terraform template. Replace every `ENTER_*` placeholder before running `plan` or `apply`.

## First-Time Setup

1. Replace placeholders in `.hcl`, `.md`, and `.ovpn.example` files.
2. Verify no placeholders are left:
   ```bash
   rg -n "ENTER_[A-Z0-9_]+" .
   ```
3. Verify no secrets are present:
   ```bash
   rg -n "BEGIN (RSA )?PRIVATE KEY|BEGIN CERTIFICATE" tech/eu-central-1/main-infra/vpn
   ```
4. Run Terragrunt from the target module directory.

## Placeholder Variables

| Placeholder | Required | Description | Primary files |
|---|---|---|---|
| `ENTER_ORGANIZATION_NAME` | Yes | Organization display/name value used in VPN client module. | `tech/eu-central-1/main-infra/vpn/vpn-client/terragrunt.hcl` |
| `ENTER_ACCOUNT_NAME` | Yes | Root account name used by Terragrunt remote-state naming. | `tech/account.hcl` |
| `ENTER_AWS_PROFILE` | Yes | Local AWS CLI profile for bootstrapping and CLI examples. | `tech/account.hcl`, `tech/eu-central-1/main-infra/iam-identity-center/README.md` |
| `ENTER_ROOT_ACCOUNT_ID` | Yes | Root/management AWS account ID (12 digits). | `tech/account.hcl`, `tech/eu-central-1/main-infra/iam-identity-center/account-assignments/terragrunt.hcl` |
| `ENTER_DEV_ACCOUNT_ID` | Yes | Development AWS account ID (12 digits). | `tech/eu-central-1/main-infra/iam-identity-center/account-assignments/terragrunt.hcl` |
| `ENTER_PROD_ACCOUNT_ID` | Yes | Production AWS account ID (12 digits). | `tech/account.hcl`, `tech/eu-central-1/main-infra/iam-identity-center/account-assignments/terragrunt.hcl` |
| `ENTER_PROD_ACCOUNT_NAME` | Optional | Account name that triggers cross-account behavior in root Terragrunt logic. | `terragrunt.hcl` |
| `ENTER_CROSS_ACCOUNT_ROLE_NAME` | Optional | IAM role name used for cross-account web-identity assumption. | `terragrunt.hcl`, `tech/account.hcl` |
| `ENTER_CROSS_ACCOUNT_EXTERNAL_ID` | Optional | External ID used by cross-account trust policy (if required). | `tech/account.hcl` |
| `ENTER_DOMAIN` | Yes | Base domain or org-domain value used by account and VPN SSO configuration. | `tech/account.hcl`, `tech/eu-central-1/main-infra/vpn/sso/vpn-endpoint/terragrunt.hcl` |
| `ENTER_AWS_REGION` | Yes | AWS region code for this folder (for example: `eu-central-1`). | `tech/eu-central-1/region.hcl` |
| `ENTER_REGION_NAME` | Yes | Human-readable region label. | `tech/eu-central-1/region.hcl` |
| `ENTER_REGION_SHORT_NAME` | Yes | Short region alias. | `tech/eu-central-1/region.hcl` |
| `ENTER_ENVIRONMENT_NAME` | Yes | Environment name used across modules (for example: `prod`, `staging`). | `tech/eu-central-1/main-infra/env.hcl` |
| `ENTER_ENVIRONMENT_SHORT_NAME` | Yes | Short environment alias. | `tech/eu-central-1/main-infra/env.hcl` |
| `ENTER_EMAIL_1` ... `ENTER_EMAIL_6` | Yes | IAM Identity Center user email values for assignments. | `tech/eu-central-1/main-infra/iam-identity-center/account-assignments/terragrunt.hcl` |
| `ENTER_VPN_SSO_NAME` | Yes | Name for SSO-based Client VPN endpoint resources. | `tech/eu-central-1/main-infra/vpn/sso/vpn-endpoint/terragrunt.hcl` |
| `ENTER_PROJECT_NAME` | Yes | Project name used in non-SSO VPN resources. | `tech/eu-central-1/main-infra/vpn/vpn-client/terragrunt.hcl` |
| `ENTER_CLIENT_CIDR_BLOCK` | Yes | VPN client CIDR range. | `tech/eu-central-1/main-infra/vpn/vpn-client/terragrunt.hcl` |
| `ENTER_INTERNAL_DNS_IP` | Optional | Internal DNS server IP for VPN clients. | `tech/eu-central-1/main-infra/vpn/vpn-client/terragrunt.hcl` |
| `ENTER_VPN_USER_1`, `ENTER_VPN_USER_2` | Optional | Example VPN client usernames. Add/remove as needed. | `tech/eu-central-1/main-infra/vpn/vpn-client/terragrunt.hcl` |
| `ENTER_SAML_DEPENDENCY_PATH` | Yes | Relative path to Terragrunt module that outputs SAML provider and certificate ARNs. | `tech/eu-central-1/main-infra/vpn/sso/vpn-endpoint/terragrunt.hcl` |
| `ENTER_HUB_VPC_DEPENDENCY_PATH` | Optional | Relative path to the shared/hub VPC dependency module used for routes. | `tech/eu-central-1/main-infra/vpn/sso/vpn-endpoint/terragrunt.hcl`, `tech/eu-central-1/main-infra/vpn/vpn-client/terragrunt.hcl` |
| `ENTER_HUB_PEERING_DEPENDENCY_PATH` | Optional | Relative path to the peering module for cross-VPC routing. | `tech/eu-central-1/main-infra/vpn/sso/vpn-endpoint/terragrunt.hcl` |
| `ENTER_CLIENT_VPN_ENDPOINT` | Yes (for real profile) | AWS Client VPN endpoint DNS name. | `tech/eu-central-1/main-infra/vpn/vpn-client/client-vpn-template.ovpn.example` |
| `ENTER_CA_CERT_PEM` | Yes (for real profile) | Full CA cert PEM block content for VPN profile. | `tech/eu-central-1/main-infra/vpn/vpn-client/client-vpn-template.ovpn.example` |
| `ENTER_CLIENT_CERT_PEM` | Yes (for real profile) | Full client cert PEM block content for VPN profile. | `tech/eu-central-1/main-infra/vpn/vpn-client/client-vpn-template.ovpn.example` |
| `ENTER_CLIENT_PRIVATE_KEY_PEM` | Yes (for real profile) | Full client private key PEM block content for VPN profile. Never commit real keys. | `tech/eu-central-1/main-infra/vpn/vpn-client/client-vpn-template.ovpn.example` |

## Deployment Notes

1. Run from module directories, for example: `tech/eu-central-1/main-infra/iam-identity-center/account-assignments`.
2. Use `terragrunt plan` before `terragrunt apply`.
3. Keep real `.ovpn` files untracked. This repository ignores `*.ovpn` and keeps only `*.ovpn.example` templates.