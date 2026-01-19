// outputs.tf

output "web_app_id" {
  description = "Resource ID of the Linux Web App."
  value       = azurerm_linux_web_app.app.id
}

output "web_app_name" {
  description = "Name of the Linux Web App."
  value       = azurerm_linux_web_app.app.name
}

output "web_app_default_hostname" {
  description = "Default hostname (FQDN) for the Web App."
  value       = azurerm_linux_web_app.app.default_hostname
}

output "web_app_service_plan_id" {
  description = "The App Service Plan ID the Web App is assigned to."
  value       = azurerm_linux_web_app.app.service_plan_id
}

output "web_app_app_settings" {
  description = "Map of app settings configured on the Web App."
  value       = try(azurerm_linux_web_app.app.app_settings, {})
}

output "web_app_container_image" {
  description = "Configured container image name (from site_config.application_stack.docker_image_name)."
  value       = try(azurerm_linux_web_app.app.site_config[0].application_stack[0].docker_image_name, null)
}

output "web_app_container_registry_url" {
  description = "Configured container registry URL (if provided)."
  value       = try(azurerm_linux_web_app.app.site_config[0].application_stack[0].docker_registry_url, null)
}

output "web_app_use_managed_identity_for_acr" {
  description = "Whether the site config is set to use managed identity for container registry."
  value       = try(azurerm_linux_web_app.app.site_config[0].container_registry_use_managed_identity, false)
}

output "web_app_startup_command" {
  description = "Container startup command (app_command_line)."
  value       = try(azurerm_linux_web_app.app.site_config[0].app_command_line, null)
}

output "web_app_vnet_integration_subnet_id" {
  description = "Subnet ID used for regional VNet integration (if provided)."
  value       = try(azurerm_linux_web_app.app.virtual_network_subnet_id, null)
}

output "web_app_tags" {
  description = "Tags on the Web App (including the auto-generated Created tag)."
  value       = azurerm_linux_web_app.app.tags
}

output "web_app_diagnostic_setting_id" {
  description = "ID of the monitor diagnostic setting for the Web App, if created."
  value       = try(azurerm_monitor_diagnostic_setting.web_app_diagnostics[0].id, null)
}

output "principal_id" {
  description = "The Managed Identity Principal ID of the web App"
  value       = azurerm_linux_web_app.app.identity[0].principal_id
}