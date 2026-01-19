#########################################################
# Outputs for Root Module
#########################################################

# Logic App Resource ID
output "logicapp_id" {
  description = "ID of the Slack Logic App (Consumption) in Prod"
  value       = module.slack_alerts_logicapp.logicapp_id
}

# HTTP Trigger Callback URL
# Use this URL to POST messages to Slack
output "logicapp_callback_url" {
  description = "HTTP Trigger URL for the Slack Logic App"
  value       = module.slack_alerts_logicapp.logicapp_callback_url
  sensitive   = true
}

# Diagnostic Setting ID
output "logicapp_diagnostic_setting_id" {
  description = "ID of the diagnostic setting for the Logic App"
  value       = module.slack_alerts_logicapp.diagnostic_setting_id
}
