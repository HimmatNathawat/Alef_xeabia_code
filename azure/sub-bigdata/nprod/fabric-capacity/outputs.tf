output "deployment_name" {
  description = "The name of the Fabric capacity deployment."
  value       = module.fabric_capacity.deployment_name
}

output "resource_group_name" {
  description = "The resource group where the Fabric capacity was deployed."
  value       = module.fabric_capacity.resource_group_name
}

output "location" {
  description = "The location of the Fabric capacity deployment."
  value       = module.fabric_capacity.location
}

output "deployment_tags" {
  description = "All tags applied to the Fabric capacity deployment."
  value       = module.fabric_capacity.deployment_tags
}

output "output_content" {
  description = "Full ARM template output from the Fabric capacity deployment."
  value       = module.fabric_capacity.output_content
  sensitive   = true
}