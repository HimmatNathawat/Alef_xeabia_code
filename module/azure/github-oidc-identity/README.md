# GitHub OIDC Identity Module

This module creates Azure AD Application with federated identity credentials for GitHub Actions to authenticate to Azure without storing secrets.

## Files

### `main.tf`

Contains the main resource definitions:

- **azuread_application**: Creates the Azure AD Application
- **azuread_service_principal**: Creates the service principal
- **azuread_application_password**: Optional client secret for service principal (conditional)
- **azurerm_key_vault_secret**: Stores service principal secret in Key Vault (conditional)
- **azuread_application_federated_identity_credential**: Creates federated identity credentials for GitHub subjects (uses for_each)
- **azurerm_role_assignment**: Assigns Azure RBAC roles to the service principal (uses for_each)

Key features:

- Passwordless authentication for GitHub Actions
- Support for multiple GitHub repositories/branches via subjects
- Automatic subject name sanitization
- Optional client secret generation
- RBAC role assignments via for_each
- Key Vault integration for secret storage

### `variables.tf`

Defines input variables:

- **display_name**: Display name for the application
- **github_subjects**: List of GitHub subjects (repo, branches) for federated identity
- **create_az_ad_app_password**: Whether to create a client secret
- **display_name_for_app_pswd**: Display name for the password
- **end_date_for_pswd_renewal**: Expiry date for the password
- **key_vault_id**: Key Vault ID for storing secrets
- **role_assignments**: Map of role assignments with:
  - **scope**: Azure resource scope
  - **role_definition_name**: Role to assign

### `outputs.tf`

Exports the following values:

- **application_id**: Client ID of the application
- **service_principal_object_id**: Object ID of the service principal
- **federated_identity_credential_names**: Names of federated identity credentials
