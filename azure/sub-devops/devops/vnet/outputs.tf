output "vnet_id" {
  description = "The ID of the devops virtual network"
  value       = module.devops_vnet.vnet_id
}

output "vnet_name" {
  description = "The name of the devops virtual network"
  value       = module.devops_vnet.vnet_name
} 
