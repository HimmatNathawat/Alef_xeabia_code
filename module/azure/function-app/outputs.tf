# output "function_app_id" {
#   description = "The ID of the Function App"
#   value       = azurerm_linux_function_app.function.id
# }

output "function_app_name" {
  description = "The Name of the Function App"
  value       = azurerm_linux_function_app.function.name
}

output "principal_id" {
  description = "The Managed Identity Principal ID of the Function App"
  value       = azurerm_linux_function_app.function.identity[0].principal_id
}

output "service_plan_id" {
  description = "The Service Plan ID"
  value       = var.service_plan_id
}

output "function_app_id" {
  value = azurerm_linux_function_app.function.id
}

output "application_insights_id" {
  description = "The ID of the Application Insights instance"
  value       = var.application_insights_enabled ? azurerm_application_insights.app_insights[0].id : null
}

output "application_insights_instrumentation_key" {
  description = "The instrumentation key of the Application Insights instance"
  value       = var.application_insights_enabled ? azurerm_application_insights.app_insights[0].instrumentation_key : null
  sensitive   = true
}

output "diagnostic_setting_id" {
  description = "The ID of the diagnostic setting for the function app"
  value       = var.enable_diagnostic_settings && var.log_analytics_workspace_id != null ? azurerm_monitor_diagnostic_setting.function_app_diagnostics[0].id : null
}