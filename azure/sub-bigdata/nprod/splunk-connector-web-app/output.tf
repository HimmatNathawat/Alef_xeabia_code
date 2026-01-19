# ------------------------------------------------------------
# Outputs
# ------------------------------------------------------------

# App Service Plan
output "service_plan_id" {
  value       = module.linux_service_plan.service_plan_id
  description = "Resource ID of the App Service Plan."
}

# Web App
output "web_app_id" {
  value       = module.splunk_connector_webapp.web_app_id
  description = "Resource ID of the Linux Web App."
}

output "web_app_default_hostname" {
  value       = module.splunk_connector_webapp.web_app_default_hostname
  description = "Default public hostname of the Web App."
}

# Private Endpoint (if your PE module exports these)
output "private_endpoint_id" {
  value       = try(module.pe-webapp-splunk-connector.private_endpoint_id, null)
  description = "Private Endpoint resource ID (if created)."
}

output "private_endpoint_ip" {
  value       = try(module.pe-webapp-splunk-connector.private_endpoint_ip, null)
  description = "Private IP address of the Web App Private Endpoint (if created)."
}

# Useful context
output "webapp_outbound_subnet_id" {
  value       = data.azurerm_subnet.subnet_webapp_outbound.id
  description = "Subnet used for Web App outbound integration."
}

output "webapp_inbound_subnet_id" {
  value       = data.azurerm_subnet.subnet_webapp_inbound.id
  description = "Subnet used for the Web App Private Endpoint."
}
