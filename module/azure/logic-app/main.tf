#########################################################
# Logic App (Consumption) with Slack Webhook Integration
# - Trigger: HTTP Request
# - Action: Send message to Slack via Incoming Webhook
# - Diagnostics: Send logs & metrics to Log Analytics
#########################################################

# -------------------------
# Logic App (Consumption)
# -------------------------
resource "azurerm_logic_app_workflow" "slack_logicapp" {
  name                = var.logicapp_name
  location            = var.location
  resource_group_name = var.resource_group_name

  identity {
    type = "SystemAssigned"
  }

  tags = var.tags
}

# -------------------------
# HTTP Trigger
# -------------------------
# This trigger exposes a callback URL. When you POST JSON with a `text` property,
# the workflow will start and pass the payload to the next action.
resource "azurerm_logic_app_trigger_http_request" "http_trigger" {
  name         = "When_a_HTTP_request_is_received"
  logic_app_id = azurerm_logic_app_workflow.slack_logicapp.id

  schema = <<SCHEMA
{
  "type": "object",
  "properties": {
    "text": { "type": "string" }
  }
}
SCHEMA
}

# -------------------------
# HTTP Action (Slack Webhook)
# -------------------------
# This action takes the payload from the trigger and sends it
# to Slack via the provided Incoming Webhook URL.
resource "azurerm_logic_app_action_http" "send_to_slack" {
  name         = "Send_to_Slack"
  logic_app_id = azurerm_logic_app_workflow.slack_logicapp.id

  method = "POST"
  uri    = var.slack_webhook_url
  body   = <<BODY
{
  "text": "@triggerBody()?['text']"
}
BODY
}

# -------------------------
# Diagnostic Settings
# -------------------------
# Enable logging and metrics for the Logic App in Log Analytics Workspace
resource "azurerm_monitor_diagnostic_setting" "logicapp_diagnostics" {
  name                       = "${var.logicapp_name}-diag"
  target_resource_id         = azurerm_logic_app_workflow.slack_logicapp.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "WorkflowRuntime"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}