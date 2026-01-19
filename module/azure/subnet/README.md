# Subnet Module

This module creates Azure Subnets within a Virtual Network.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_subnet**: Creates a subnet within the specified virtual network with configurable address prefixes and service endpoints

Key features:

- Supports service endpoints configuration
- Can delegate subnet to services
- Supports route tables and network security groups association

### `variables.tf`

Defines input variables:

- **name**: The name of the subnet
- **resource_group_name**: The name of the resource group
- **virtual_network_name**: The name of the virtual network
- **address_prefixes**: The address prefixes for the subnet
- **service_endpoints**: List of service endpoints to enable
- **delegation**: Subnet delegation configuration
- **enforce_private_link_endpoint_network_policies**: Enable/disable network policies for private endpoints
- **enforce_private_link_service_network_policies**: Enable/disable network policies for private link services
- **tags**: Tags to apply to the subnet

### `outputs.tf`

Exports the following values:

- **subnet_id**: The ID of the subnet
- **subnet_name**: The name of the subnet
- **subnet_address_prefixes**: The address prefixes of the subnet
