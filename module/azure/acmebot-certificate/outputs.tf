output "acmebot_function_allowed_ip_addresses" {
  description = "Allowed IP address for function app"
  value       = module.keyvault_acmebot.allowed_ip_addresses
}

output "acmebot_api_key" {
  description = "The API key for the principal used with functionapp"
  value       = module.keyvault_acmebot.api_key
}

output "acmebot_principal_id" {
  description = "Acmebot Principal ID"
  value       = module.keyvault_acmebot.principal_id
}

output "documentation_id" {
  description = "The resource ID of the certificate documentation deployment"
  value       = azurerm_resource_group_template_deployment.cert_documentation.id
}
