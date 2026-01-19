output "rg_ibdaa_nprod_id" {
  description = "The ID of the resource group"
  value       = module.rg_ibdaa_nprod.resource_group_id
}

output "rg_ibdaa_nprod_name" {
  description = "The name of the resource group"
  value       = module.rg_ibdaa_nprod.resource_group_name
}

output "rg_ibdaa_nprod_location" {
  description = "The location of the resource group"
  value       = module.rg_ibdaa_nprod.resource_group_location
}
