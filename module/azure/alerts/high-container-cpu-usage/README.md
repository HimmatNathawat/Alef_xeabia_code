# AKS Pods High CPU Alert

Creates an Azure Monitor Scheduled Query Rules Alert v2 that detects high average CPU usage across AKS containers using `InsightsMetrics`.

## Usage

```hcl
module "aks_pods_high_cpu_alert" {
  source = "./module/azure/alerts/high-container-cpu-usage"

  monitoring_rg        = "rg-monitoring"
  monitoring_location  = "East US"
  log_analytics_id     = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id      = ["/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."]

  alert_name        = "pods-high-cpu"
  alert_description = "Average container CPU > 90%"
  alert_severity    = 2
  alert_frequency   = "PT5M"
  alert_window      = "PT15M"
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `monitoring_rg` | Resource group for monitoring resources | `string` | Yes |
| `monitoring_location` | Location for monitoring resources | `string` | Yes |
| `log_analytics_id` | Resource ID of the Log Analytics Workspace | `string` | Yes |
| `alert_name` | Name of the alert | `string` | Yes |
| `alert_description` | Description for the alert | `string` | Yes |
| `alert_severity` | Severity (0=Critical, 4=Verbose) | `number` | Yes |
| `alert_frequency` | Frequency ISO8601 (e.g., PT5M) | `string` | Yes |
| `alert_window` | Lookback window ISO8601 (e.g., PT15M) | `string` | Yes |
| `action_group_id` | Action Group ID(s) to send the alert | `list(string)` | Yes |
| `tags` | Tags to apply to the alert | `map(string)` | No (default: `{}`) |

## Outputs

- `pods_high_cpu_alert_id`
- `pods_high_cpu_alert_name`
- `pods_high_cpu_alert_description`
- `pods_high_cpu_alert_query`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
