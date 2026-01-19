output "vnet_id" {
  description = "The ID of the production virtual network"
  value       = module.prod_vnet.vnet_id
}

output "vnet_name" {
  description = "The name of the production virtual network"
  value       = module.prod_vnet.vnet_name
} 