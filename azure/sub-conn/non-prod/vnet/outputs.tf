output "vnet_id" {
  description = "The ID of the non-production virtual network"
  value       = module.nprod_vnet.vnet_id
}

output "vnet_name" {
  description = "The name of the non-production virtual network"
  value       = module.nprod_vnet.vnet_name
} 