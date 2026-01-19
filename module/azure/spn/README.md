# Service Principal (SPN) Module

This Terraform module creates an Azure Active Directory (Azure AD) application and service principal (SPN) with optional client secret generation. Service principals are used for non-interactive authentication to Azure resources.

## Features

- **Application Registration**: Creates Azure AD application registration
- **Service Principal**: Automatically creates service principal from application
- **Client Secret**: Optional client secret generation for authentication
- **Lifecycle Protection**: Prevents accidental modification of critical settings
- **Duplicate Prevention**: Prevents duplicate application names

## Usage

```hcl
module "spn" {
  source = "../../module/azure/spn"

  name          = "spn-terraform-prod"
  create_secret = true
}
```

## Prerequisites

- Azure AD permissions to create applications and service principals
- Required provider: `azuread` (HashiCorp AzureAD provider)

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| name | Display name of the Azure AD application / SPN | string | yes | - |
| create_secret | Whether to create a new client secret | bool | no | false |

## Outputs

| Name | Description |
|------|-------------|
| app_id | Client ID (Application ID) of the Azure AD application |
| sp_id | Object ID of the service principal |
| object_id | Object ID of the Azure AD application |
| client_secret | Client secret value (sensitive, only if create_secret is true) |

## Examples

### Basic Service Principal

```hcl
module "spn" {
  source = "../../module/azure/spn"

  name          = "spn-terraform"
  create_secret = false
}
```

### Service Principal with Secret

```hcl
module "spn" {
  source = "../../module/azure/spn"

  name          = "spn-terraform-prod"
  create_secret = true
}

# Use the secret (sensitive output)
output "client_secret" {
  value     = module.spn.client_secret
  sensitive = true
}
```

### Multiple Service Principals

```hcl
module "spn_terraform" {
  source = "../../module/azure/spn"

  name          = "spn-terraform"
  create_secret = true
}

module "spn_github_actions" {
  source = "../../module/azure/spn"

  name          = "spn-github-actions"
  create_secret = true
}

module "spn_ci_cd" {
  source = "../../module/azure/spn"

  name          = "spn-ci-cd"
  create_secret = false
}
```

### Assign RBAC Role

```hcl
module "spn" {
  source = "../../module/azure/spn"

  name          = "spn-contributor"
  create_secret = true
}

# Assign Contributor role to subscription
resource "azurerm_role_assignment" "spn_contributor" {
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = "Contributor"
  principal_id         = module.spn.sp_id
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azuread | >= 2.0 |

## Notes

- The module creates both an Azure AD application and a service principal
- Application names must be unique within the Azure AD tenant
- Client secrets are sensitive and should be stored securely (e.g., Azure Key Vault)
- The module includes lifecycle rules to prevent accidental modification of:
  - Required resource access
  - API permissions
  - Web/Public client settings
  - Federated credentials (OIDC)
  - App roles and OAuth2 permissions
- Client secrets have expiration dates (default: 1 year)
- Service principals can be used for:
  - Terraform authentication
  - CI/CD pipeline authentication
  - Application authentication
  - Automation scripts
- The `app_id` (client ID) is not sensitive and can be used in configuration
- The `client_secret` should never be committed to version control
- Use managed identities when possible instead of service principals with secrets
