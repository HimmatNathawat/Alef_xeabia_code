# MongoDB Atlas VNet Peering Module

This module creates VNet peering between Azure Virtual Network and MongoDB Atlas using the MongoDB Atlas provider.

## Features

- Bidirectional network connectivity between Azure and MongoDB Atlas
- Automatic VNet peering from MongoDB Atlas side
- RBAC integration for secure access
- Support for conditional network container creation
- **Conditional Service Principal Creation**: Use `create_service_principal` to control whether a new Azure AD service principal is created for the provided `application_id`, or the existing service principal is read.

## Files

### `main.tf`

Contains the main resource definitions:

- **Data sources**: MongoDB Atlas project lookup and Azure client configuration
- **azuread_service_principal**: Conditionally creates or reads service principal for MongoDB Atlas
- **azurerm_role_definition**: Creates custom RBAC role for VNet peering operations
- **azurerm_role_assignment**: Assigns VNet peering role to the service principal
- **mongodbatlas_network_container**: Creates network container in MongoDB Atlas (conditional)
- **mongodbatlas_network_peering**: Creates the peering connection

### `variables.tf`

Defines input variables:

- **atlas_project_name**: Name of the MongoDB Atlas project
- **application_id**: Azure AD application ID for MongoDB Atlas
- **create_service_principal**: Whether to create a new service principal or read the existing one
- **azure_tenant_id**: Azure tenant ID
- **azure_subscription_id**: Azure subscription ID
- **azure_resource_group_name**: Azure resource group name
- **azure_vnet_name**: Azure VNet name
- **atlas_cidr_block**: CIDR block for MongoDB Atlas network
- **create_network_container**: Whether to create network container
- **atlas_container_id**: Existing network container ID (if not creating)

### `outputs.tf`

Exports the following values:

- **network_peering_id**: MongoDB Atlas peering ID
- **network_container_id**: Network container ID
- **service_principal_object_id**: Service principal object ID (selected based on `create_service_principal`)

### `versions.tf`

Specifies required providers:

- **mongodbatlas**: MongoDB Atlas provider (>= 1.1.1)
- **azurerm**: Azure provider (>= 4.0)

## Usage Example

```hcl
module "atlas_vnet_peering" {
  source                   = "./module/azure/mongodb-atlas-vnet-peering"
  atlas_project_name       = "my-atlas-project"
  application_id           = "<your-app-id>"
  create_service_principal = true # Set to false to use existing service principal
  azure_tenant_id          = "<your-tenant-id>"
  azure_subscription_id    = "<your-subscription-id>"
  azure_resource_group_name= "<your-rg>"
  azure_vnet_name          = "<your-vnet>"
  atlas_cidr_block         = "10.0.0.0/24"
  create_network_container = true
}
```

## Conditional Service Principal Logic

- If `create_service_principal` is `true`, the module creates a new Azure AD service principal for the given `application_id`.
- If `create_service_principal` is `false`, the module reads the existing service principal for the given `application_id`.
- The correct service principal object ID is used for role assignment and outputs.

## Outputs

- `service_principal_object_id`: The object ID of the service principal used for role assignment.
- `network_peering_id`: The ID of the MongoDB Atlas network peering.
- `network_container_id`: The ID of the MongoDB Atlas network container.

## Notes

- The module supports importing existing role definitions and assignments if needed.
- The MongoDB Atlas side handles the peering connection automatically.
