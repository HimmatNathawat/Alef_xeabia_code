# Resource Group Module

This module creates an Azure Resource Group with lifecycle management and automatic tagging.

## Files

### `main.tf`

Contains the main resource definition for creating an Azure Resource Group:

- Creates the resource group with the specified name and location
- Applies tags including an automatic "Created" timestamp
- Implements lifecycle rules to prevent accidental destruction
- Ignores changes to the "Created" tag to prevent resource recreation

### `variables.tf`

Defines input variables for the module:

- **name**: The name of the resource group
- **location**: The Azure region where the resource group will be created
- **tags**: Tags to apply to the resource group (optional, defaults to empty map)

### `outputs.tf`

Exports the following values:

- **resource_group_id**: The ID of the resource group
- **resource_group_name**: The name of the resource group
- **resource_group_location**: The location of the resource group
