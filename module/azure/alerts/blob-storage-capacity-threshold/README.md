# Blob Storage Capacity Threshold Alert

Creates an Azure Monitor Scheduled Query Rules Alert v2 that evaluates Storage `UsedCapacity` and alerts when average used capacity crosses a percentage threshold.

## Usage

```hcl
module "blob_storage_capacity_threshold" {
  source = "./module/azure/alerts/blob-storage-capacity-threshold"

  resource_group_name        = "rg-monitoring"
  location                   = "East US"
  log_analytics_workspace_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id            = "/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."

  # optional
  alert_name                  = "blob-storage-capacity-threshold"
  description                 = "Alert when blob storage capacity usage is high"
  enabled                     = true
  severity                    = 2
  evaluation_frequency        = "PT5M"
  window_duration             = "PT5M"
  capacity_threshold_percent  = 80
  total_capacity_bytes        = 1099511627776
  time_bin                    = "5m"
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | Name of the blob capacity alert | `string` | No (default: `"blob-storage-capacity-threshold"`) |
| `resource_group_name` | Resource group name | `string` | Yes |
| `location` | Azure location | `string` | Yes |
| `description` | Alert description | `string` | No (default: `"Alert when blob storage capacity usage is high"`) |
| `enabled` | Whether the alert is enabled | `bool` | No (default: `true`) |
| `severity` | Alert severity (0-4) | `number` | No (default: `2`) |
| `evaluation_frequency` | How often to evaluate | `string` | No (default: `"PT5M"`) |
| `window_duration` | Time window to evaluate | `string` | No (default: `"PT5M"`) |
| `log_analytics_workspace_id` | Log Analytics workspace resource ID | `string` | Yes |
| `capacity_threshold_percent` | Storage capacity threshold percentage | `number` | No (default: `80`) |
| `total_capacity_bytes` | Total storage capacity in bytes | `number` | No (default: `1099511627776`) |
| `time_bin` | Time bin for aggregation | `string` | No (default: `"5m"`) |
| `time_aggregation_method` | Time aggregation method | `string` | No (default: `"Average"`) |
| `operator` | Comparison operator | `string` | No (default: `"GreaterThan"`) |
| `action_group_id` | Action group resource ID | `string` | Yes |
| `tags` | Resource tags | `map(string)` | No (default: `{}`) |

## Outputs

- `blob_capacity_alert_id`
- `blob_capacity_alert_name`
- `blob_capacity_alert_description`
- `blob_capacity_alert_scope`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
