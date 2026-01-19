output "rg_gcc_id" {
  description = "The ID of the resource group"
  value       = module.rg_gcc.resource_group_id
}

output "rg_gcc_name" {
  description = "The name of the resource group"
  value       = module.rg_gcc.resource_group_name
}

output "rg_gcc_location" {
  description = "The location of the resource group"
  value       = module.rg_gcc.resource_group_location
}
