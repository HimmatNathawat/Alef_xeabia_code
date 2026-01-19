# Logic App Module

This module creates an Azure Logic App (Consumption) with HTTP trigger and Slack webhook integration.

## Files

### `main.tf`

Contains the main resource definitions:

- **azurerm_logic_app_workflow**: Creates the Logic App workflow with:
  - System-assigned managed identity
  - Tag configuration
- **azurerm_logic_app_trigger_http_request**: Creates HTTP trigger with:
  - Custom JSON schema for request validation
  - Callback URL generation
- **azurerm_logic_app_action_http**: Creates HTTP action for Slack integration:
  - Webhook URL configuration
  - Payload transformation
- **azurerm_monitor_diagnostic_setting**: Optional diagnostic settings for monitoring

Key features:

- Serverless workflow orchestration
- HTTP request trigger
- Integration with Slack for notifications
- Managed identity for secure authentication
- Diagnostic logging and metrics

### `variables.tf`

Defines input variables:

- **logicapp_name**: Name of the Logic App
- **resource_group_name**: Resource group name
- **location**: Azure region
- **slack_webhook_url**: Slack incoming webhook URL (sensitive)
- **log_analytics_workspace_id**: Log Analytics workspace ID
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **logic_app_id**: The ID of the Logic App
- **logic_app_name**: The name of the Logic App
- **trigger_url**: The HTTP trigger callback URL
- **logic_app_identity_principal_id**: Managed identity principal ID
