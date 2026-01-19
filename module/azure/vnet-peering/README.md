# Virtual Network Peering Module

This module creates bidirectional Virtual Network (VNet) peering connections between Azure Virtual Networks across subscriptions or within the same subscription.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_virtual_network_peering**: Creates VNet peerings with:
  - Support for multiple peerings via for_each
  - Configurable access controls
  - Bidirectional peering support
  - Allow virtual network access option
  - Allow forwarded traffic option
- Lifecycle rules to prevent accidental deletion

Key features:

- Hub and spoke network architecture support
- Cross-subscription peering
- Traffic forwarding control
- Network isolation with controlled connectivity

## Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| `peerings` | Map of VNet peering configurations | map(object) | yes |

### `variables.tf`

Defines input variables:

- **peerings**: Map of peering configurations with:
  - **peering_name**: Name of the peering connection
  - **resource_group_name**: Resource group name
  - **virtual_network_name**: Source virtual network name
  - **remote_virtual_network_id**: Target virtual network ID
  - **allow_virtual_network_access**: Allow traffic from remote VNet
  - **allow_forwarded_traffic**: Allow forwarded traffic from remote VNet

### `outputs.tf`

Exports the following values:

- **peering_ids**: IDs of the created peerings
