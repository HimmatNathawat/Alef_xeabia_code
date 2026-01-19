# Network Outbound Traffic Spike Alert

Creates an Azure Monitor Scheduled Query Rules Alert that detects spikes in outbound flows from NSG flow logs.

## Usage

```hcl
module "network_outbound_spike_alert" {
  source = "./module/azure/alerts/network-outbound-traffic-spike"

  resource_group_name        = "rg-monitoring"
  location                   = "East US"
  log_analytics_workspace_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id            = "/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."

  # optional
  alert_name           = "network-outbound-spike"
  description          = "Alert when outbound flows spike"
  enabled              = true
  severity             = 2
  frequency_minutes    = 5
  time_window_minutes  = 10
  threshold            = 100
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | Name of the alert | `string` | Yes |
| `resource_group_name` | Resource Group name where the alert will be created | `string` | Yes |
| `location` | Azure region of the alert | `string` | Yes |
| `description` | Description of the alert | `string` | Yes |
| `severity` | Severity level of the alert | `number` | Yes |
| `enabled` | Whether the alert is enabled | `bool` | Yes |
| `frequency_minutes` | Evaluation frequency in minutes | `number` | Yes |
| `time_window_minutes` | Time window in minutes for the query | `number` | Yes |
| `threshold` | Threshold for triggering the alert | `number` | Yes |
| `log_analytics_workspace_id` | ID of the Log Analytics workspace to query | `string` | Yes |
| `action_group_id` | ID of the action group to trigger when alert fires | `string` | Yes |
| `tags` | Tags to assign to the alert | `map(string)` | No (default: `{}`) |

## Outputs

- `alert_id`
- `alert_name`
- `alert_description`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
