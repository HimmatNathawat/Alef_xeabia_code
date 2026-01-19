# High Memory Usage Alert

Creates an Azure Monitor Scheduled Query Rules Alert v2 that monitors VM memory usage using the `% Committed Bytes In Use` counter.

## Usage

```hcl
module "high_memory_usage_alert" {
  source = "./module/azure/alerts/high-memory-usage"

  resource_group_name        = "rg-monitoring"
  location                   = "East US"
  log_analytics_workspace_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id            = "/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."

  # optional
  alert_name            = "vm-memory-alert"
  description           = "Alert when VM memory usage is high"
  enabled               = true
  severity              = 2
  evaluation_frequency  = "PT5M"
  window_duration       = "PT10M"
  threshold             = 80
  time_bin              = "10m"
  time_aggregation_method = "Average"
  operator              = "GreaterThan"
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | Name of the VM memory alert | `string` | No (default: `"vm-memory-alert"`) |
| `resource_group_name` | Resource group name | `string` | Yes |
| `location` | Azure location | `string` | Yes |
| `description` | Alert description | `string` | No (default: `"Alert when VM memory usage is high"`) |
| `enabled` | Whether the alert is enabled | `bool` | No (default: `true`) |
| `severity` | Alert severity (0-4) | `number` | No (default: `2`) |
| `evaluation_frequency` | How often to evaluate | `string` | No (default: `"PT5M"`) |
| `window_duration` | Time window to evaluate | `string` | No (default: `"PT10M"`) |
| `log_analytics_workspace_id` | Log Analytics workspace resource ID | `string` | Yes |
| `threshold` | Memory percentage threshold | `number` | No (default: `80`) |
| `time_bin` | Time bin for aggregation | `string` | No (default: `"10m"`) |
| `time_aggregation_method` | Time aggregation method | `string` | No (default: `"Average"`) |
| `operator` | Comparison operator | `string` | No (default: `"GreaterThan"`) |
| `action_group_id` | Action group resource ID | `string` | Yes |
| `tags` | Resource tags | `map(string)` | No (default: `{}`) |

## Outputs

- `vm_memory_alert_id`
- `vm_memory_alert_name`
- `vm_memory_alert_description`
- `vm_memory_alert_scope`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
