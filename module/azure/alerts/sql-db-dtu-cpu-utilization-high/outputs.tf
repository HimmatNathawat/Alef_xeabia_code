output "sql_high_dtu_alert_id" {
  description = "The ID of the SQL High DTU Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.sql_high_dtu.id
}

output "sql_high_dtu_alert_name" {
  description = "The name of the SQL High DTU Alert"
  value       = azurerm_monitor_scheduled_query_rules_alert_v2.sql_high_dtu.name
}
