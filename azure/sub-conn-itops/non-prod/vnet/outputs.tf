output "vnet_name" {
  description = "Name of the created virtual network"
  value       = module.itops_conn_nprod_vnet.vnet_name
}

output "vnet_id" {
  description = "ID of the created virtual network"
  value       = module.itops_conn_nprod_vnet.vnet_id
}

output "vnet_address_space" {
  description = "Address space of the virtual network"
  value       = module.itops_conn_nprod_vnet.vnet_address_space
}
