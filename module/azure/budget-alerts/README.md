# Budget Alerts Module

This Terraform module creates Azure consumption budget alerts and optional cost anomaly detection for subscriptions. It helps monitor and control cloud spending with configurable thresholds and notifications.

## Features

- **Subscription Budgets**: Create consumption budgets at subscription level
- **Multiple Time Grains**: Support for Monthly, Quarterly, and Annually budgets
- **Flexible Notifications**: Configurable notification thresholds and operators
- **Cost Anomaly Detection**: Optional cost anomaly alerts for unexpected spending
- **Filtering**: Support for dimension and tag-based budget filtering
- **Contact Management**: Email notifications and role-based alerts

## Usage

```hcl
module "budget_alerts" {
  source = "../../module/azure/budget-alerts"

  budget_name    = "budget-alert-production"
  subscription_id = "/subscriptions/12345678-1234-1234-1234-123456789012"
  budget_amount  = 10000
  time_grain     = "Monthly"
  start_date     = "2024-01-01"
  end_date       = "2024-12-31"
  
  contact_emails = [
    "admin@example.com",
    "finance@example.com"
  ]

  notifications = [
    {
      enabled        = true
      threshold      = 80
      operator       = "GreaterThan"
      threshold_type = "Actual"
    },
    {
      enabled        = true
      threshold      = 100
      operator       = "GreaterThan"
      threshold_type = "Actual"
    },
    {
      enabled        = true
      threshold      = 110
      operator       = "GreaterThan"
      threshold_type = "Forecasted"
    }
  ]

  enable_anomaly_alerts = true

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| budget_name | Name of the budget alert | string | yes | - |
| subscription_id | Azure subscription ID | string | yes | - |
| budget_amount | Budget amount in USD | number | yes | - |
| time_grain | Time grain for the budget (Monthly, Quarterly, Annually) | string | no | "Monthly" |
| start_date | Start date for the budget in YYYY-MM-DD format | string | yes | - |
| end_date | End date for the budget in YYYY-MM-DD format (optional) | string | no | null |
| contact_emails | List of email addresses to receive notifications | list(string) | yes | - |
| enable_anomaly_alerts | Enable creation of Cost Management anomaly alert | bool | no | true |
| notifications | List of notification configurations | list(object) | no | See below |
| filter_dimensions | Filter dimensions for the budget | list(object) | no | [] |
| filter_tags | Filter tags for the budget | list(object) | no | [] |

### Notification Object

Each notification object supports:
- `enabled`: Enable/disable the notification (bool)
- `threshold`: Threshold percentage (number)
- `operator`: Comparison operator - "GreaterThan" or "LessThan" (string)
- `threshold_type`: "Actual" or "Forecasted" (string, optional, default: "Actual")
- `contact_roles`: List of Azure role names for role-based notifications (list(string), optional)
- `contact_groups`: List of action group IDs (list(string), optional)

### Filter Objects

**Dimension Filter:**
- `name`: Dimension name (e.g., "ResourceGroupName", "ServiceName")
- `operator`: "In" or "NotIn"
- `values`: List of values to filter

**Tag Filter:**
- `name`: Tag name
- `operator`: "In" or "NotIn"
- `values`: List of tag values

## Outputs

| Name | Description |
|------|-------------|
| budget_id | ID of the budget alert |
| budget_name | Name of the budget alert |
| budget_amount | Budget amount configured |
| subscription_id | Subscription ID the budget is applied to |

## Examples

### Basic Monthly Budget

```hcl
module "budget_alerts" {
  source = "../../module/azure/budget-alerts"

  budget_name     = "monthly-budget"
  subscription_id = var.subscription_id
  budget_amount   = 5000
  time_grain      = "Monthly"
  start_date      = "2024-01-01"
  contact_emails   = ["admin@example.com"]
}
```

### Budget with Resource Group Filter

```hcl
module "budget_alerts" {
  source = "../../module/azure/budget-alerts"

  budget_name     = "rg-budget"
  subscription_id = var.subscription_id
  budget_amount   = 2000
  time_grain      = "Monthly"
  start_date      = "2024-01-01"
  contact_emails   = ["admin@example.com"]

  filter_dimensions = [
    {
      name     = "ResourceGroupName"
      operator = "In"
      values   = ["rg-prod", "rg-staging"]
    }
  ]
}
```

### Budget with Tag Filter

```hcl
module "budget_alerts" {
  source = "../../module/azure/budget-alerts"

  budget_name     = "tag-budget"
  subscription_id = var.subscription_id
  budget_amount   = 3000
  time_grain      = "Monthly"
  start_date      = "2024-01-01"
  contact_emails   = ["admin@example.com"]

  filter_tags = [
    {
      name     = "Environment"
      operator = "In"
      values   = ["Production"]
    }
  ]
}
```

### Quarterly Budget with Multiple Thresholds

```hcl
module "budget_alerts" {
  source = "../../module/azure/budget-alerts"

  budget_name     = "quarterly-budget"
  subscription_id = var.subscription_id
  budget_amount   = 30000
  time_grain      = "Quarterly"
  start_date      = "2024-01-01"
  contact_emails   = ["admin@example.com", "finance@example.com"]

  notifications = [
    {
      enabled        = true
      threshold      = 50
      operator       = "GreaterThan"
      threshold_type = "Actual"
    },
    {
      enabled        = true
      threshold      = 75
      operator       = "GreaterThan"
      threshold_type = "Actual"
    },
    {
      enabled        = true
      threshold      = 90
      operator       = "GreaterThan"
      threshold_type = "Actual"
    },
    {
      enabled        = true
      threshold      = 100
      operator       = "GreaterThan"
      threshold_type = "Forecasted"
    }
  ]

  enable_anomaly_alerts = true
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |
| azapi | >= 1.0 (for anomaly alerts) |

## Notes

- Budget amounts are specified in USD
- Start date format: YYYY-MM-DD (will be normalized to include time if needed)
- Subscription ID can be provided with or without the "/subscriptions/" prefix
- Anomaly alerts require a Cost Management view to be created
- Multiple notifications can be configured for different threshold levels
- Forecasted thresholds help predict budget overruns before they occur
- Filter dimensions and tags allow scoping budgets to specific resources
- Contact roles enable notifications to users with specific Azure roles
- The module automatically normalizes subscription IDs and dates
