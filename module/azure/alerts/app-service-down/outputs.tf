output "appservice_alert_id" {
  description = "The ID of the App Service Down Log Analytics Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.appservice_down.id
}

output "appservice_alert_name" {
  description = "The name of the App Service Down Log Analytics Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.appservice_down.name
}

output "appservice_alert_description" {
  description = "Description of the App Service Down Log Analytics Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.appservice_down.description
}

output "appservice_alert_scope" {
  description = "The scope (Log Analytics workspace) for this alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.appservice_down.scopes
}
