output "resource_group_id" {
  description = "The ID of the monitoring resource group"
  value       = module.monitoring_rg.resource_group_id
}

output "resource_group_name" {
  description = "The name of the monitoring resource group"
  value       = module.monitoring_rg.resource_group_name
} 