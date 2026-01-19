# High CPU Utilization Alert

Creates an Azure Monitor Scheduled Query Rules Alert v2 that evaluates `% Processor Time` and alerts when average CPU exceeds a threshold.

## Usage

```hcl
module "high_cpu_utilization_alert" {
  source = "./module/azure/alerts/high-cpu-utilization"

  monitoring_rg        = "rg-monitoring"
  monitoring_location  = "East US"
  log_analytics_id     = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_ids     = ["/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."]

  # optional
  alert_name         = "high-cpu-alert"
  alert_description  = "CPU > 85% for 5 minutes"
  alert_severity     = 2
  alert_threshold    = 85
  alert_frequency    = "PT5M"
  alert_window       = "PT5M"
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `monitoring_rg` | Resource group for monitoring resources | `string` | Yes |
| `monitoring_location` | Location for monitoring resources | `string` | Yes |
| `log_analytics_id` | Resource ID of the Log Analytics Workspace | `string` | Yes |
| `alert_name` | Name of the alert | `string` | No (default: `"high-cpu-alert"`) |
| `alert_description` | Description of the alert | `string` | No (default: `"CPU > 85% for 5 minutes"`) |
| `alert_severity` | Severity (0=Critical, 4=Verbose) | `number` | No (default: `2`) |
| `alert_threshold` | Threshold for CPU usage percentage | `number` | No (default: `85`) |
| `alert_frequency` | Evaluation frequency ISO8601 (e.g., PT5M) | `string` | No (default: `"PT5M"`) |
| `alert_window` | Time window ISO8601 (e.g., PT5M) | `string` | No (default: `"PT5M"`) |
| `action_group_ids` | List of Action Group IDs to notify | `list(string)` | Yes |
| `tags` | Resource tags | `map(string)` | No (default: `{}`) |

## Outputs

- `high_cpu_alert_id`
- `high_cpu_alert_name`
- `high_cpu_alert_description`
- `high_cpu_alert_threshold`
- `high_cpu_alert_query`
- `high_cpu_alert_scope`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
