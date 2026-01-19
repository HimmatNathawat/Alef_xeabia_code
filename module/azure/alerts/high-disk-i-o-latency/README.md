# High Disk I/O Latency Alert

Creates an Azure Monitor Scheduled Query Rules Alert v2 that detects elevated disk read/write latency from the `Perf` table.

## Usage

```hcl
module "high_disk_io_latency_alert" {
  source = "./module/azure/alerts/high-disk-i-o-latency"

  resource_group_name        = "rg-monitoring"
  location                   = "East US"
  log_analytics_workspace_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id            = "/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."

  # optional
  alert_name                = "high-disk-i-o-latency"
  description               = "Alert when disk latency is high"
  enabled                   = true
  severity                  = 2
  evaluation_frequency      = "PT5M"
  window_duration           = "PT5M"
  threshold_ms              = 20
  time_bin                  = "5m"
  time_aggregation_method   = "Average"
  operator                  = "GreaterThan"
  number_of_evaluation_periods = 1
  minimum_failing_periods      = 1
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | Name of the disk latency alert | `string` | No (default: `"high-disk-i-o-latency"`) |
| `resource_group_name` | Resource group name | `string` | Yes |
| `location` | Azure location | `string` | Yes |
| `description` | Alert description | `string` | No (default: `"Alert when disk latency is high"`) |
| `enabled` | Whether the alert is enabled | `bool` | No (default: `true`) |
| `severity` | Alert severity (0-4) | `number` | No (default: `2`) |
| `evaluation_frequency` | How often to evaluate | `string` | No (default: `"PT5M"`) |
| `window_duration` | Time window to evaluate | `string` | No (default: `"PT5M"`) |
| `log_analytics_workspace_id` | Log Analytics workspace resource ID | `string` | Yes |
| `threshold_ms` | Disk latency threshold in milliseconds | `number` | No (default: `20`) |
| `time_bin` | Time bin for aggregation | `string` | No (default: `"5m"`) |
| `time_aggregation_method` | Time aggregation method | `string` | No (default: `"Average"`) |
| `operator` | Comparison operator | `string` | No (default: `"GreaterThan"`) |
| `number_of_evaluation_periods` | Number of evaluation periods | `number` | No (default: `1`) |
| `minimum_failing_periods` | Minimum failing periods to trigger alert | `number` | No (default: `1`) |
| `action_group_id` | Action group resource ID | `string` | Yes |
| `tags` | Resource tags | `map(string)` | No (default: `{}`) |

## Outputs

- `disk_latency_alert_id`
- `disk_latency_alert_name`
- `disk_latency_alert_description`
- `disk_latency_alert_scope`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
