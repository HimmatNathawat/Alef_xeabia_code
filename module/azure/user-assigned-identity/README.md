# User Assigned Managed Identity Module

This module creates an Azure User Assigned Managed Identity with proper lifecycle management and automatic tagging.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_user_assigned_identity**: Creates the user-assigned managed identity
- Automatic tagging with timestamp
- Lifecycle rules to prevent accidental deletion

Key features:

- Provides identity independent of any Azure resource lifecycle
- Can be assigned to multiple Azure resources
- Used for authentication without storing credentials

### `variables.tf`

Defines input variables:

- **name**: The name of the user-assigned identity
- **resource_group_name**: The name of the resource group
- **location**: The Azure region
- **tags**: Tags to apply to the identity (optional, defaults to empty map)

### `outputs.tf`

Exports the following values:

- **user_assigned_identity_id**: The ID of the user-assigned identity
- **user_assigned_identity_principal_id**: The principal ID of the user-assigned identity
- **user_assigned_identity_client_id**: The client ID of the user-assigned identity
