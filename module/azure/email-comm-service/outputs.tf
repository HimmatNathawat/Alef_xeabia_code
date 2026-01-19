output "communication_service_id" {
  description = "ID of the Communication Service"
  value       = azurerm_communication_service.main.id
}

output "communication_service_name" {
  description = "Name of the Communication Service"
  value       = azurerm_communication_service.main.name
}

output "communication_service_endpoint" {
  description = "Endpoint URL for the Communication Service"
  value       = "https://${azurerm_communication_service.main.name}.communication.azure.com"
}

output "primary_connection_string" {
  description = "Primary connection string for Communication Service"
  value       = azurerm_communication_service.main.primary_connection_string
  sensitive   = true
}

output "secondary_connection_string" {
  description = "Secondary connection string for Communication Service"
  value       = azurerm_communication_service.main.secondary_connection_string
  sensitive   = true
}

output "primary_key" {
  description = "Primary access key for Communication Service"
  value       = azurerm_communication_service.main.primary_key
  sensitive   = true
}

output "secondary_key" {
  description = "Secondary access key for Communication Service"
  value       = azurerm_communication_service.main.secondary_key
  sensitive   = true
}

output "email_service_id" {
  description = "ID of the Email Communication Service"
  value       = var.create_email_service ? azurerm_email_communication_service.main[0].id : null
}

output "email_service_name" {
  description = "Name of the Email Communication Service"
  value       = var.create_email_service ? azurerm_email_communication_service.main[0].name : null
}

output "email_domain_id" {
  description = "ID of the Email Domain"
  value       = var.create_email_service && var.email_domain_name != null ? azurerm_email_communication_service_domain.main[0].id : null
}

output "email_domain_from_sender_domain" {
  description = "From sender domain for email (use for sending emails)"
  value       = var.create_email_service && var.email_domain_name != null ? azurerm_email_communication_service_domain.main[0].from_sender_domain : null
}

output "email_domain_mail_from_sender_domain" {
  description = "Mail from sender domain for email"
  value       = var.create_email_service && var.email_domain_name != null ? azurerm_email_communication_service_domain.main[0].mail_from_sender_domain : null
}

output "email_domain_verification_records" {
  description = "DNS verification records for custom domain"
  value = var.create_email_service && var.email_domain_name != null && var.email_domain_management == "CustomerManaged" ? {
    domain_verification = try(azurerm_email_communication_service_domain.main[0].verification_records, null)
  } : null
}

output "resource_group_name" {
  description = "Name of the resource group"
  value       = local.rg_name
}

output "resource_group_location" {
  description = "Location of the resource group"
  value       = local.rg_location
}

output "data_location" {
  description = "Data residency location"
  value       = var.data_location
}