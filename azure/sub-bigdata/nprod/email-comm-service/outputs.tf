################################################################################
# outputs.tf (Root Module)
################################################################################

# Communication Service Outputs
output "acs_endpoint" {
  description = "Communication Service endpoint"
  value       = module.email_comm_service.communication_service_endpoint
}

output "acs_id" {
  description = "Communication Service ID"
  value       = module.email_comm_service.communication_service_id
}

output "acs_name" {
  description = "Communication Service name"
  value       = module.email_comm_service.communication_service_name
}

# Connection Strings (Sensitive)
output "primary_connection_string" {
  description = "Primary connection string (sensitive)"
  value       = module.email_comm_service.primary_connection_string
  sensitive   = true
}

output "secondary_connection_string" {
  description = "Secondary connection string (sensitive)"
  value       = module.email_comm_service.secondary_connection_string
  sensitive   = true
}

# Access Keys (Sensitive)
output "primary_key" {
  description = "Primary access key (sensitive)"
  value       = module.email_comm_service.primary_key
  sensitive   = true
}

output "secondary_key" {
  description = "Secondary access key (sensitive)"
  value       = module.email_comm_service.secondary_key
  sensitive   = true
}

# Email Service Outputs
output "email_service_id" {
  description = "Email Service ID"
  value       = module.email_comm_service.email_service_id
}

output "email_service_name" {
  description = "Email Service name"
  value       = module.email_comm_service.email_service_name
}

output "email_domain_id" {
  description = "Email Domain ID"
  value       = module.email_comm_service.email_domain_id
}

output "email_from_domain" {
  description = "Use this domain for sending emails"
  value       = module.email_comm_service.email_domain_from_sender_domain
}

output "email_mail_from_domain" {
  description = "Mail from sender domain"
  value       = module.email_comm_service.email_domain_mail_from_sender_domain
}

# DNS Configuration (CRITICAL for CustomerManaged domains)
output "dns_verification_records" {
  description = "Add these DNS records to verify your custom domain"
  value       = module.email_comm_service.email_domain_verification_records
}

# Resource Group Info
output "resource_group_name" {
  description = "Resource group name"
  value       = module.email_comm_service.resource_group_name
}

output "resource_group_location" {
  description = "Resource group location"
  value       = module.email_comm_service.resource_group_location
}

output "data_location" {
  description = "Data residency location"
  value       = module.email_comm_service.data_location
}