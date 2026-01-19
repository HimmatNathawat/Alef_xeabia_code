# AKS Pod CrashLoopBackOff Alert

This Terraform module creates an Azure Monitor scheduled query rule alert to monitor AKS pods that enter the CrashLoopBackOff state.

## Description

The alert monitors Kubernetes pods in Azure Kubernetes Service (AKS) clusters and triggers when pods enter the CrashLoopBackOff state, indicating that pods are repeatedly failing to start successfully. This is a critical alert for maintaining application availability and identifying problematic deployments.

## Features

- Monitors AKS pods for CrashLoopBackOff status
- Configurable restart count threshold
- Customizable evaluation frequency and time windows
- Integration with Azure Monitor Action Groups for notifications
- Supports tagging for resource organization

## Usage

```hcl
module "aks_pod_crashloop_alert" {
  source = "./module/azure/alerts/aks-pod-crashloopbackoff"

  alert_name                    = "aks-pod-crashloop-alert"
  resource_group_name          = "rg-monitoring"
  location                     = "East US"
  log_analytics_workspace_id   = "/subscriptions/xxx/resourceGroups/xxx/providers/Microsoft.OperationalInsights/workspaces/xxx"
  action_group_id              = "/subscriptions/xxx/resourceGroups/xxx/providers/microsoft.insights/actiongroups/xxx"
  
  # Optional parameters
  description                  = "Alert when AKS pods enter CrashLoopBackOff state"
  severity                    = 1
  restart_threshold           = 3
  evaluation_frequency        = "PT5M"
  window_duration             = "PT10M"
  
  tags = {
    Environment = "Production"
    Team        = "Platform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|----------|
| `alert_name` | Name of the AKS pod crashloop alert | `string` | No |
| `resource_group_name` | Resource group name | `string` | Yes |
| `location` | Azure location | `string` | Yes |
| `log_analytics_workspace_id` | Log Analytics workspace resource ID | `string` | Yes |
| `action_group_id` | Action group resource ID | `string` | Yes |
| `description` | Alert description | `string` | No |
| `enabled` | Whether the alert is enabled | `bool` | No |
| `severity` | Alert severity (0-4) | `number` | No |
| `evaluation_frequency` | How often to evaluate | `string` | No |
| `window_duration` | Time window to evaluate | `string` | No |
| `restart_threshold` | Number of restarts to trigger alert | `number` | No |
| `time_bin` | Time bin for aggregation | `string` | No |
| `time_aggregation_method` | Time aggregation method | `string` | No |
| `operator` | Comparison operator | `string` | No |
| `minimum_failing_periods` | Minimum failing periods to trigger alert | `number` | No |
| `number_of_evaluation_periods` | Number of evaluation periods | `number` | No |
| `tags` | Resource tags | `map(string)` | No |

## Outputs

| Name | Description |
|------|-------------|
| `alert_id` | AKS pod crashloop alert resource ID |
| `alert_name` | AKS pod crashloop alert name |

## KQL Query

The alert uses the following KQL query to detect pods in CrashLoopBackOff state:

```kql
KubePodInventory
| where ContainerID != ""
| where ContainerStatusReason == "CrashLoopBackOff"
| summarize RestartCount = count() by Name, ContainerID, bin(TimeGenerated, 10m)
| where RestartCount > 3
```

## Prerequisites

- AKS cluster with Container Insights enabled
- Log Analytics workspace with Container Insights solution
- Azure Monitor Action Group for notifications

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Resources Created

- `azurerm_monitor_scheduled_query_rules_alert_v2` - The scheduled query rule alert

## Notes

- The alert monitors the `KubePodInventory` table in Log Analytics
- Default restart threshold is set to 3 restarts within a 10-minute window
- The alert uses a 5-minute evaluation frequency by default
- Ensure Container Insights is properly configured on your AKS cluster
