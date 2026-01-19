# API Slow Response Time Alert

Creates an Azure Monitor Scheduled Query Rules Alert v2 that analyzes `FunctionAppLogs` for slow executions and alerts when average duration exceeds a threshold.

## Usage

```hcl
module "api_slow_response_time_alert" {
  source = "./module/azure/alerts/slow-api-response-time"

  resource_group_name        = "rg-monitoring"
  location                   = "East US"
  log_analytics_workspace_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id            = "/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."

  # optional
  alert_name             = "api-slow-response"
  description            = "Alert when API execution time is high"
  severity               = 2
  enabled                = true
  evaluation_frequency   = "PT5M"
  window_duration        = "PT10M"
  time_bin               = "5m"
  threshold_ms           = 1000
  time_aggregation_method = "Average"
  operator               = "GreaterThan"
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | The name of the API Slow Response alert | `string` | Yes |
| `resource_group_name` | The resource group for the alert | `string` | Yes |
| `location` | The Azure location of the alert | `string` | Yes |
| `description` | Description of the alert | `string` | Yes |
| `severity` | Severity of the alert (0=Sev0, 1=Sev1, ...) | `number` | Yes |
| `enabled` | Enable or disable the alert | `bool` | Yes |
| `evaluation_frequency` | Evaluation frequency (ISO 8601 duration) | `string` | Yes |
| `window_duration` | Time window for evaluation (ISO 8601 duration) | `string` | Yes |
| `log_analytics_workspace_id` | Log Analytics workspace ID for querying | `string` | Yes |
| `time_bin` | Time bin for summarizing metrics (e.g., '5m') | `string` | Yes |
| `threshold_ms` | Threshold in milliseconds for slow API responses | `number` | Yes |
| `time_aggregation_method` | Time aggregation method (e.g., 'Average') | `string` | Yes |
| `operator` | Comparison operator (e.g., 'GreaterThan') | `string` | Yes |
| `action_group_id` | Action Group ID to notify | `string` | Yes |
| `tags` | Tags for the alert resource | `map(string)` | Yes |

## Outputs

- `alert_id`
- `alert_name`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
