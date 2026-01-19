# Application Gateway WAF Block Spike Alert

This Terraform module creates an Azure Monitor scheduled query rule alert to monitor Application Gateway Web Application Firewall (WAF) for unusual spikes in blocked requests.

## Description

The alert monitors Application Gateway WAF logs to detect when there's a significant spike in blocked requests, which could indicate a potential security attack or misconfiguration. This helps security teams quickly respond to potential threats and maintain application security.

## Features

- Monitors Application Gateway WAF blocked requests
- Configurable threshold for spike detection
- Customizable evaluation frequency and time windows
- Integration with Azure Monitor Action Groups for notifications
- Supports tagging for resource organization

## Usage

```hcl
module "app_gateway_waf_alert" {
  source = "./module/azure/alerts/app-gateway-waf-block-spike"

  alert_name                    = "app-gateway-waf-block-spike"
  resource_group_name          = "rg-monitoring"
  location                     = "East US"
  description                  = "Alert when WAF blocks spike"
  severity                    = 2
  frequency_minutes           = 5
  time_window_minutes         = 10
  threshold                   = 100
  log_analytics_workspace_id  = "/subscriptions/xxx/resourceGroups/xxx/providers/Microsoft.OperationalInsights/workspaces/xxx"
  action_group_id             = "/subscriptions/xxx/resourceGroups/xxx/providers/microsoft.insights/actiongroups/xxx"
  
  tags = {
    Environment = "Production"
    Team        = "Security"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | Name of the WAF block spike alert | `string` | Yes |
| `resource_group_name` | Resource group for the alert | `string` | Yes |
| `location` | Azure region for the alert | `string` | Yes |
| `description` | Description of the alert | `string` | Yes |
| `severity` | Alert severity (0=Sev0, 4=Sev4) | `number` | Yes |
| `frequency_minutes` | How often the alert query runs (minutes) | `number` | Yes |
| `time_window_minutes` | Time window for the query (minutes) | `number` | Yes |
| `threshold` | Number of blocked requests threshold to trigger alert | `number` | Yes |
| `log_analytics_workspace_id` | Log Analytics workspace resource ID | `string` | Yes |
| `action_group_id` | Action group ID for notifications | `string` | Yes |
| `enabled` | Whether the alert is enabled | `bool` | No |
| `tags` | Tags to apply to the alert | `map(string)` | No |

## Outputs

| Name | Description |
|------|-------------|
| `alert_id` | The ID of the WAF block spike alert |
| `alert_name` | The name of the WAF block spike alert |

## KQL Query

The alert uses the following KQL query to detect WAF block spikes:

```kql
AzureDiagnostics
| where Category == "ApplicationGatewayFirewallLog"
| where action_s == "Blocked"
| summarize blocked_count = count() by bin(TimeGenerated, 10m), Resource, ResourceId, clientIp_s, ruleName_s
| where blocked_count > 100
```

## Prerequisites

- Application Gateway with WAF enabled
- Log Analytics workspace with Application Gateway diagnostics enabled
- Azure Monitor Action Group for notifications

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Resources Created

- `azurerm_monitor_scheduled_query_rules_alert` - The scheduled query rule alert

## Notes

- The alert monitors the `AzureDiagnostics` table with `ApplicationGatewayFirewallLog` category
- Default threshold is set to 100 blocked requests within the time window
- The alert groups by resource, client IP, and rule name for detailed analysis
- Ensure Application Gateway diagnostics are properly configured
