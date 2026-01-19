output "vnet_id" {
  description = "The ID of the security virtual network"
  value       = module.security_vnet.vnet_id
}

output "vnet_name" {
  description = "The name of the security virtual network"
  value       = module.security_vnet.vnet_name
} 