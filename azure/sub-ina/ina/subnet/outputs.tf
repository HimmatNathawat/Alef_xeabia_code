# VNet outputs
output "vnet_id" {
  description = "The ID of the existing VNet"
  value       = data.azurerm_virtual_network.idn_vnet.id
}

output "vnet_name" {
  description = "The name of the existing VNet"
  value       = data.azurerm_virtual_network.idn_vnet.name
}

output "vnet_address_space" {
  description = "The address space of the existing VNet"
  value       = data.azurerm_virtual_network.idn_vnet.address_space
}

# Subnet outputs

output "iaas_subnet_id" {
  description = "ID of workload subnet"
  value       = module.subnet-iaas.subnet_id
}

output "iaas_subnet_name" {
  description = "Name of IaaS subnet"
  value       = module.subnet-iaas.subnet_name
}

output "aks_subnet_id" {
  description = "ID of AKS subnet"
  value       = module.subnet-aks.subnet_id
}

output "aks_subnet_name" {
  description = "Name of AKS subnet"
  value       = module.subnet-aks.subnet_name
}

output "app_gw_subnet_id" {
  description = "ID of Application Gateway subnet"
  value       = module.subnet-lb.subnet_id
}

output "app_gw_subnet_name" {
  description = "Name of Application Gateway subnet"
  value       = module.subnet-lb.subnet_name
}

output "mysql_subnet_id" {
  description = "ID of DB subnet"
  value       = module.subnet-mysql.subnet_id
}

output "mysql_subnet_name" {
  description = "Name of MySQL DB subnet"
  value       = module.subnet-mysql.subnet_name
}

output "postgres_subnet_id" {
  description = "ID of PostgreSQL DB subnet"
  value       = module.subnet-postgres.subnet_id
}

output "postgres_subnet_name" {
  description = "Name of PostgreSQL DB subnet"
  value       = module.subnet-postgres.subnet_name
}

output "fapp_subnet_id" {
  description = "ID of Function App subnet"
  value       = module.subnet-fapp.subnet_id
}

output "fapp_subnet_name" {
  description = "Name of Function App subnet"
  value       = module.subnet-fapp.subnet_name
}