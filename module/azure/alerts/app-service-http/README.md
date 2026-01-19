# App Service HTTP 5xx Alert

Creates an Azure Monitor Scheduled Query Rules Alert v2 that monitors `AppServiceHTTPLogs` and triggers on excessive HTTP 5xx responses.

## Usage

```hcl
module "app_service_http_5xx_alert" {
  source = "./module/azure/alerts/app-service-http"

  resource_group_name        = "rg-monitoring"
  location                   = "East US"
  log_analytics_workspace_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id            = "/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."

  # optional
  alert_name           = "app-service-http-5xx"
  description          = "Alert when App Service has HTTP 5xx errors"
  severity             = 1
  enabled              = true
  evaluation_frequency = "PT5M"
  window_duration      = "PT5M"
  threshold            = 10
  time_bin             = "5m"
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | Name of the App Service HTTP 5xx alert | `string` | No (default: `"app-service-http-5xx"`) |
| `resource_group_name` | Resource group name | `string` | Yes |
| `location` | Azure location | `string` | Yes |
| `description` | Alert description | `string` | No (default: `"Alert when App Service has HTTP 5xx errors"`) |
| `enabled` | Whether the alert is enabled | `bool` | No (default: `true`) |
| `severity` | Alert severity (0-4) | `number` | No (default: `1`) |
| `evaluation_frequency` | How often to evaluate | `string` | No (default: `"PT5M"`) |
| `window_duration` | Time window to evaluate | `string` | No (default: `"PT5M"`) |
| `log_analytics_workspace_id` | Log Analytics workspace resource ID | `string` | Yes |
| `threshold` | Number of 5xx errors to trigger alert | `number` | No (default: `10`) |
| `time_bin` | Time bin for aggregation | `string` | No (default: `"5m"`) |
| `time_aggregation_method` | Time aggregation method | `string` | No (default: `"Total"`) |
| `operator` | Comparison operator | `string` | No (default: `"GreaterThan"`) |
| `action_group_id` | Action group resource ID | `string` | Yes |
| `tags` | Resource tags | `map(string)` | No (default: `{}`) |
| `kql_window_duration` | Time window duration used in KQL (e.g., 5m, 10m) | `string` | No (default: `"5m"`) |
| `http_status_column` | Column in `AppServiceHTTPLogs` containing HTTP status code | `string` | No (default: `"scStatus"`) |

## Outputs

- `alert_id`
- `alert_name`
- `alert_description`
- `alert_scope`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
