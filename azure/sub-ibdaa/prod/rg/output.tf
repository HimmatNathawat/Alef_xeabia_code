output "rg_ibdaa_prod_id" {
  description = "The ID of the resource group"
  value       = module.rg_ibdaa_prod.resource_group_id
}

output "rg_ibdaa_prod_name" {
  description = "The name of the resource group"
  value       = module.rg_ibdaa_prod.resource_group_name
}

output "rg_ibdaa_prod_location" {
  description = "The location of the resource group"
  value       = module.rg_ibdaa_prod.resource_group_location
}
