# SQL Database DTU/CPU Utilization High Alert

Creates an Azure Monitor Scheduled Query Rules Alert v2 that evaluates SQL metric `dtu_consumption_percent` and alerts when average DTU exceeds a threshold.

## Usage

```hcl
module "sql_db_dtu_cpu_high_alert" {
  source = "./module/azure/alerts/sql-db-dtu-cpu-utilization-high"

  resource_group_name        = "rg-monitoring"
  location                   = "East US"
  log_analytics_workspace_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id            = "/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."

  # optional
  alert_name           = "sql-db-dtu-cpu-high"
  description          = "Alert when SQL DTU utilization is high"
  severity             = 2
  enabled              = true
  evaluation_frequency = "PT5M"
  window_duration      = "PT10M"
  time_bin             = "5m"
  threshold            = 85
  operator             = "GreaterThan"
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | The name of the SQL High DTU alert | `string` | Yes |
| `resource_group_name` | Resource group where the alert will be created | `string` | Yes |
| `location` | Azure location where the alert resource will reside | `string` | Yes |
| `description` | Description of the alert purpose | `string` | Yes |
| `severity` | Severity of the alert (0=Sev0/P1, 1=Sev1/P2, etc.) | `number` | Yes |
| `enabled` | Flag to enable or disable the alert | `bool` | Yes |
| `log_analytics_workspace_id` | The ID of the Log Analytics workspace to query | `string` | Yes |
| `evaluation_frequency` | How often the rule runs (ISO 8601, e.g., PT5M) | `string` | Yes |
| `window_duration` | Evaluation window (ISO 8601, e.g., PT10M) | `string` | Yes |
| `time_bin` | Time bin size for summarizing metrics (e.g., 5m) | `string` | Yes |
| `threshold` | Threshold value that triggers the alert | `number` | Yes |
| `operator` | Comparison operator (GreaterThan, LessThan, etc.) | `string` | Yes |
| `action_group_id` | Azure Monitor Action Group to notify | `string` | Yes |
| `tags` | Tags to apply to the alert resource | `map(string)` | No (default: `{}`) |

## Outputs

- `sql_high_dtu_alert_id`
- `sql_high_dtu_alert_name`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
