# Azure Monitor Action Group Module

This Terraform module creates an Azure Monitor Action Group for alert notifications with webhook support.

## Features

- **Webhook Integration**: Support for custom notification channels (Slack, Teams, custom webhooks)
- **Alert Schema**: Configurable common alert schema usage
- **Flexible Configuration**: Multiple webhook receivers with individual settings
- **Simple Setup**: Easy configuration for monitoring and alerting

## Usage

```hcl
module "action_group" {
  source = "../../module/azure/action-group"

  # Basic Configuration
  name                = "ag-example"
  resource_group_name = "rg-example"
  short_name         = "example"

  # Webhook Receivers
  webhook_receivers = [
    {
      name                    = "slack-webhook"
      service_uri             = "https://hooks.slack.com/services/..."
      use_common_alert_schema = true
    },
    {
      name                    = "teams-webhook"
      service_uri             = "https://outlook.office.com/webhook/..."
      use_common_alert_schema = true
    }
  ]

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| name | Name of the Action Group | string | yes |
| resource_group_name | Resource group where the Action Group will be created | string | yes |
| short_name | Short name for the Action Group (<= 12 chars) | string | yes |
| webhook_receivers | List of webhook receivers | list(object) | no |
| tags | Tags to apply to the Key Vault | map(string) | no |

## Outputs

| Name | Description |
|------|-------------|
| action_group_id | The ID of the action group |
| action_group_name | The name of the action group |

## Examples

### Basic Action Group

```hcl
module "basic_action_group" {
  source = "../../module/azure/action-group"

  name                = "ag-basic"
  resource_group_name = "rg-example"
  short_name         = "basic"
}
```

### Action Group with Multiple Webhooks

<!-- ```hcl
module "multi_webhook_action_group" {
  source = "../../module/azure/action-group"

  name                = "ag-multi-webhook"
  resource_group_name = "rg-example"
  short_name         = "multi"

  webhook_receivers = [
    {
      name                    = "slack-alerts"
      service_uri             = "<SLACK_WEBHOOK_URL>"
      use_common_alert_schema = true
    },
    {
      name                    = "teams-alerts"
      service_uri             = "https://outlook.office.com/webhook/..."
      use_common_alert_schema = true
    },
    {
      name                    = "custom-webhook"
      service_uri             = "https://custom-webhook.example.com/alerts"
      use_common_alert_schema = false
    }
  ]
} -->


## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- Short name must be 12 characters or less
- Webhook receivers support both common alert schema and custom formats
- Multiple webhook receivers can be configured for different notification channels
- The module provides a simple interface for setting up monitoring notifications
