# DNS Query Failure Rate Alert

Creates an Azure Monitor Scheduled Query Rules Alert that evaluates DNS query logs and triggers when the failure rate exceeds a threshold.

## Usage

```hcl
module "dns_query_failure_rate_alert" {
  source = "./module/azure/alerts/dns-query-failure-rate"

  resource_group_name        = "rg-monitoring"
  location                   = "East US"
  log_analytics_workspace_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.OperationalInsights/workspaces/..."
  action_group_id            = "/subscriptions/.../resourceGroups/.../providers/microsoft.insights/actiongroups/..."

  # optional
  alert_name              = "dns-query-failure-rate"
  description             = "Alert when DNS failure rate is high"
  enabled                 = true
  severity                = 2
  frequency_minutes       = 5
  time_window_minutes     = 5
  failure_rate_threshold  = 5
  tags = { Environment = "Production" }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | Name of the DNS failure alert | `string` | No (default: `"dns-query-failure-rate"`) |
| `resource_group_name` | Resource group name | `string` | Yes |
| `location` | Azure location | `string` | Yes |
| `description` | Alert description | `string` | No (default: `"Alert when DNS failure rate is high"`) |
| `enabled` | Whether the alert is enabled | `bool` | No (default: `true`) |
| `severity` | Alert severity (0-4) | `number` | No (default: `2`) |
| `frequency_minutes` | How often to check (in minutes) | `number` | No (default: `5`) |
| `time_window_minutes` | Time window to evaluate (in minutes) | `number` | No (default: `5`) |
| `log_analytics_workspace_id` | Log Analytics workspace resource ID | `string` | Yes |
| `failure_rate_threshold` | DNS failure rate percentage threshold | `number` | No (default: `5`) |
| `action_group_id` | Action group resource ID | `string` | Yes |
| `tags` | Resource tags | `map(string)` | No (default: `{}`) |

## Outputs

- `dns_failure_alert_id`
- `dns_failure_alert_name`
- `dns_failure_alert_description`
- `dns_failure_alert_scope`

## Requirements

- terraform >= 1.0
- azurerm >= 3.0
