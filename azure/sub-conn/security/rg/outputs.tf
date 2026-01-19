output "resource_group_id" {
  description = "The ID of the security resource group"
  value       = module.security_rg.resource_group_id
}

output "resource_group_name" {
  description = "The name of the security resource group"
  value       = module.security_rg.resource_group_name
} 