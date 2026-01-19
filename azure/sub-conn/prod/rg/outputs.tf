output "resource_group_id" {
  description = "The ID of the production resource group"
  value       = module.prod_rg.resource_group_id
}

output "resource_group_name" {
  description = "The name of the production resource group"
  value       = module.prod_rg.resource_group_name
} 