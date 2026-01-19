# Private DNS Zone Module

This module creates Azure Private DNS Zones and VNet links for private endpoint DNS resolution.

## Files

### `main.tf`

Contains the main resource definitions:

- **azurerm_private_dns_zone**: Creates private DNS zones (supports multiple zones via for_each) with:
  - Configurable zone names
  - Automatic tagging
  - Lifecycle management
- **azurerm_private_dns_zone_virtual_network_link**: Creates VNet links with:
  - Support for single VNet (backward compatibility)
  - Support for multiple VNets
  - Configurable registration enabled/disabled
  - Dynamic link name configuration

Key features:

- Multiple DNS zones support
- Flexible VNet linking (single or multiple VNets)
- Automatic registration control
- Used with private endpoints for service name resolution

### `variables.tf`

Defines input variables:

- **dns_zones**: Map of DNS zone configurations with:
  - **zone_name**: Full DNS zone name (e.g., privatelink.blob.core.windows.net)
  - **link_name**: Name for the VNet link
- **resource_group_name**: Resource group name
- **vnet_id**: Single VNet ID (for single VNet scenario)
- **vnet_links**: Map of VNet link configurations with:
  - **vnet_id**: Virtual network ID
  - **link_name**: Link name
  - **registration_enabled**: Enable automatic VM registration
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **dns_zone_ids**: IDs of the DNS zones
- **dns_zone_names**: Names of the DNS zones
- **vnet_link_ids**: IDs of the VNet links
