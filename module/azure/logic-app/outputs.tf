#########################################################
# Outputs for Logic App Consumption Module
#########################################################

# Logic App Resource ID
output "logicapp_id" {
  description = "ID of the Logic App"
  value       = azurerm_logic_app_workflow.slack_logicapp.id
}

# HTTP Trigger Callback URL
# Use this URL to POST messages that will go to Slack
output "logicapp_callback_url" {
  description = "Callback URL for the HTTP trigger"
  value       = azurerm_logic_app_trigger_http_request.http_trigger.callback_url
  sensitive   = true
}

# Diagnostic Setting ID
output "diagnostic_setting_id" {
  description = "ID of the diagnostic setting for Logic App"
  value       = azurerm_monitor_diagnostic_setting.logicapp_diagnostics.id
}
