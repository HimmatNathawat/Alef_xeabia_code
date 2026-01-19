output "resource_group_id" {
  description = "The ID of the non-production resource group"
  value       = module.global_shared_rg.resource_group_id
}

output "resource_group_name" {
  description = "The name of the non-production resource group"
  value       = module.global_shared_rg.resource_group_name
} 