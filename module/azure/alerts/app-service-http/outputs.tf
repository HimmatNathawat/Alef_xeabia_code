output "alert_id" {
  value = azurerm_monitor_scheduled_query_rules_alert_v2.app_service_http5xx.id
}

output "alert_name" {
  value = azurerm_monitor_scheduled_query_rules_alert_v2.app_service_http5xx.name
}

output "alert_description" {
  value = azurerm_monitor_scheduled_query_rules_alert_v2.app_service_http5xx.description
}

output "alert_scope" {
  value = azurerm_monitor_scheduled_query_rules_alert_v2.app_service_http5xx.scopes
}
