# VM Unavailable (Heartbeat) Alert

Creates an Azure Monitor Scheduled Query Rules Alert v2 that detects missing `Heartbeat` records and alerts when a VM stops sending heartbeats.

## Usage

```hcl
module "vm_unavailable_alert" {
  source = "./module/azure/alerts/vm-unavailable"

  resource_group_name        = "rg-monitoring"
  location                   = "East US"
  log_analytics_workspace_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id            = "/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."

  # optional
  alert_name            = "vm-unavailable"
  description           = "Alert when VM heartbeats are missing"
  severity              = 2
  enabled               = true
  evaluation_frequency  = "PT5M"
  window_duration       = "PT10M"
  heartbeat_threshold_minutes = 10
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | The name of the VM Heartbeat alert | `string` | Yes |
| `resource_group_name` | The resource group where the alert will be created | `string` | Yes |
| `location` | Azure location of the alert | `string` | Yes |
| `description` | Description of the alert | `string` | Yes |
| `severity` | Severity of the alert (0=Sev0/P1, 1=Sev1/P2, etc.) | `number` | Yes |
| `enabled` | Flag to enable or disable the alert | `bool` | Yes |
| `log_analytics_workspace_id` | ID of the Log Analytics workspace to query | `string` | Yes |
| `evaluation_frequency` | How often the rule evaluates (ISO 8601, e.g., PT5M) | `string` | Yes |
| `window_duration` | Evaluation window (ISO 8601, e.g., PT10M) | `string` | Yes |
| `heartbeat_threshold_minutes` | Minutes without heartbeat to trigger the alert | `number` | Yes |
| `action_group_id` | Azure Monitor Action Group to notify | `string` | Yes |
| `tags` | Tags to apply to the alert | `map(string)` | No (default: `{}`) |

## Outputs

- `vm_heartbeat_alert_id`
- `vm_heartbeat_alert_name`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
