output "bastion_id" {
  description = "The ID of the Bastion Host"
  value       = azurerm_bastion_host.bastion.id
}

output "bastion_name" {
  description = "The name of the Bastion Host"
  value       = azurerm_bastion_host.bastion.name
}

output "public_ip_id" {
  description = "The ID of the Public IP used for the Bastion Host"
  value       = azurerm_public_ip.bastion_pip.id
}

output "public_ip_address" {
  description = "The public IP address of the Bastion Host"
  value       = azurerm_public_ip.bastion_pip.ip_address
}

output "subnet_id" {
  description = "The ID of the subnet created for the Bastion Host"
  value       = var.create_subnet ? azurerm_subnet.bastion_subnet[0].id : var.subnet_id
}
