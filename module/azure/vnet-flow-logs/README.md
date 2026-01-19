# Virtual Network Flow Logs Module

This module configures Network Watcher flow logs for Azure Virtual Networks with optional Traffic Analytics integration.

## Files

### `main.tf`

Contains the main resource definitions:

- **Data sources**: Fetches Network Watcher instances for specified regions
- **azurerm_network_watcher_flow_log**: Creates flow logs for each VNet with:
  - Storage account integration for log storage
  - Configurable retention policies
  - Traffic Analytics integration (optional)
  - Version 2 flow log format
  - Region-specific Network Watcher usage

Key features:

- Centralized network flow logging
- Integration with Network Watcher
- Traffic Analytics for network insights
- Configurable log retention
- Support for multiple VNets and regions

## Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| `regions` | List of regions to ensure Network Watcher exists | list(string) | yes |
| `network_watcher_resource_group` | Resource group name where Network Watchers reside | string | yes |
| `vnet_ids` | Map of VNet name to VNet resource ID | map(string) | yes |
| `vnet_region_map` | Map of VNet name to its region (must be in regions list) | map(string) | yes |
| `storage_account_id` | Storage account ID to write flow logs | string | yes |
| `retention_days` | Retention days for flow logs (0 to disable) | number | no (default: 30) |
| `traffic_analytics_enabled` | Enable Traffic Analytics to LAW | bool | no (default: true) |
| `law_workspace_id` | LAW customer/workspace ID | string | yes |
| `law_workspace_region` | LAW region (for Traffic Analytics) | string | yes |
| `law_workspace_resource_id` | LAW resource ID | string | yes |
| `traffic_analytics_interval_minutes` | Traffic Analytics interval in minutes (10, 60) | number | no (default: 10) |
| `tags` | Tags to apply to the resource | map(string) | no (default: {}) |

### `variables.tf`

Defines input variables:

- **regions**: List of regions where Network Watchers exist
- **network_watcher_resource_group**: Resource group containing Network Watchers
- **vnet_ids**: Map of VNet IDs to enable flow logging
- **vnet_region_map**: Map of VNet to region mapping
- **storage_account_id**: Storage account ID for log storage
- **retention_days**: Number of days to retain logs (0 disables retention)
- **traffic_analytics_enabled**: Enable Traffic Analytics
- **law_workspace_id**: Log Analytics workspace ID
- **law_workspace_region**: Log Analytics workspace region
- **law_workspace_resource_id**: Log Analytics workspace resource ID
- **traffic_analytics_interval_minutes**: Traffic Analytics processing interval
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **flow_log_ids**: IDs of the flow log resources
