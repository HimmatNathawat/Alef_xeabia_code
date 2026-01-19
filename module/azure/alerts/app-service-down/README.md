# App Service Down Alert

Creates an Azure Monitor Scheduled Query Rules Alert v2 that detects when an App Service stops emitting HTTP logs for a configurable window, indicating the app may be down.

## Usage

```hcl
module "app_service_down_alert" {
  source = "./module/azure/alerts/app-service-down"

  alert_name                 = "appservice-down"
  resource_group_name        = "rg-monitoring"
  location                   = "East US"
  description                = "Alert when App Service stops emitting logs"
  severity                   = 2
  enabled                    = true
  evaluation_frequency       = "PT5M"
  window_duration            = "PT10M"
  time_bin                   = "5m"
  threshold                  = 0
  log_analytics_workspace_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id            = "/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."

  tags = {
    Environment = "Production"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | Name of the alert | `string` | Yes |
| `resource_group_name` | Resource group for the alert | `string` | Yes |
| `location` | Azure region for the alert | `string` | Yes |
| `description` | Description of the alert | `string` | Yes |
| `severity` | Severity of the alert | `number` | Yes |
| `enabled` | Whether the alert is enabled | `bool` | No (default: `true`) |
| `evaluation_frequency` | Evaluation frequency e.g., PT5M | `string` | Yes |
| `window_duration` | Window duration e.g., PT10M | `string` | Yes |
| `time_bin` | Time bin for summarize in KQL e.g., 5m | `string` | Yes |
| `threshold` | Threshold to trigger alert | `number` | Yes |
| `log_analytics_workspace_id` | Log Analytics workspace ID | `string` | Yes |
| `action_group_id` | Action group ID to trigger | `string` | Yes |
| `tags` | Resource tags | `map(string)` | No (default: `{}`) |
| `kql_window_duration` | KQL-friendly duration for App Service down alert (e.g., 10m, 5m, 1h) | `string` | No (default: "10m") |

## Outputs

- `appservice_alert_id`: The ID of the alert
- `appservice_alert_name`: The name of the alert
- `appservice_alert_description`: Description of the alert
- `appservice_alert_scope`: The scope (Log Analytics workspace)

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
