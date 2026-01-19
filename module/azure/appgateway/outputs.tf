output "application_gateway_id" {
  description = "The ID of the Application Gateway"
  value       = azurerm_application_gateway.main.id
}

output "application_gateway_name" {
  description = "The name of the Application Gateway"
  value       = azurerm_application_gateway.main.name
}

output "application_gateway_backend_address_pool_id" {
  description = "The ID of the backend address pool"
  value       = [for pool in azurerm_application_gateway.main.backend_address_pool : pool.id if pool.name == "backend-pool"][0]
}

output "application_gateway_backend_address_pool_name" {
  description = "The name of the backend address pool"
  value       = [for pool in azurerm_application_gateway.main.backend_address_pool : pool.name if pool.name == "backend-pool"][0]
}

output "application_gateway_frontend_ip_configuration_id" {
  description = "The ID of the frontend IP configuration"
  value       = azurerm_application_gateway.main.frontend_ip_configuration[0].id
}

output "application_gateway_frontend_ip_configuration_name" {
  description = "The name of the frontend IP configuration"
  value       = azurerm_application_gateway.main.frontend_ip_configuration[0].name
}

output "application_gateway_frontend_ip_configuration_public_ip_address_id" {
  description = "The ID of the public IP address"
  value       = azurerm_application_gateway.main.frontend_ip_configuration[0].public_ip_address_id
}

output "public_ip_address" {
  description = "The public IP address of the Application Gateway"
  value       = azurerm_public_ip.appgw.ip_address
}

output "public_ip_address_id" {
  description = "The ID of the public IP address"
  value       = azurerm_public_ip.appgw.id
}

output "public_ip_address_name" {
  description = "The name of the public IP address"
  value       = azurerm_public_ip.appgw.name
}

output "private_ip_address" {
  description = "Private IP address of the Application Gateway (from private frontend config)"
  value       = try([for fic in azurerm_application_gateway.main.frontend_ip_configuration : fic.private_ip_address if fic.name == "private-frontend-ip-configuration"][0], null)
}

output "application_gateway_identity" {
  description = "The identity of the Application Gateway"
  value       = azurerm_application_gateway.main.identity
}

output "application_gateway_waf_configuration" {
  description = "The WAF configuration of the Application Gateway"
  value       = azurerm_application_gateway.main.waf_configuration
}

output "diagnostic_setting_id" {
  description = "The ID of the diagnostic setting for the Application Gateway"
  value       = var.enable_diagnostic_settings && var.log_analytics_workspace_id != null ? azurerm_monitor_diagnostic_setting.appgw_diagnostics[0].id : null
}

# Application Insights Outputs
output "application_insights_id" {
  description = "The ID of the Application Insights instance"
  value       = var.enable_application_insights ? azurerm_application_insights.appgw_insights[0].id : null
}

output "application_insights_instrumentation_key" {
  description = "The instrumentation key of the Application Insights instance"
  value       = var.enable_application_insights ? azurerm_application_insights.appgw_insights[0].instrumentation_key : null
  sensitive   = true
}

output "application_insights_connection_string" {
  description = "The connection string of the Application Insights instance"
  value       = var.enable_application_insights ? azurerm_application_insights.appgw_insights[0].connection_string : null
  sensitive   = true
} 