# Route Table Module

This module creates an Azure Route Table with configurable routes for network traffic routing.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_route_table**: Creates the route table with:
  - Dynamic route blocks based on input configuration
  - Configurable next hop types (Internet, VirtualAppliance, VnetLocal, VirtualNetworkGateway, None)
  - Next hop IP address support for VirtualAppliance

Key features:

- Flexible route configuration
- Support for custom routing (e.g., for NVAs, firewalls)
- Dynamic route creation
- Automatic tagging

### `variables.tf`

Defines input variables:

- **route_table_name**: Name of the route table
- **location**: Azure region
- **resource_group_name**: Resource group name
- **routes**: List of route configurations:
  - **name**: Route name
  - **address_prefix**: Destination CIDR
  - **next_hop_type**: Next hop type (Internet, VirtualAppliance, etc.)
  - **next_hop_in_ip_address**: IP address for VirtualAppliance (optional)
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **route_table_id**: The ID of the route table
- **route_table_name**: The name of the route table
