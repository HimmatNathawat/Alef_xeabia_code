# ------------------------------------------------------------
# Outputs for BigData Prod Route Table and Associations
# ------------------------------------------------------------

# Route Table Outputs
output "route_table_name" {
  description = "Name of the Route Table for BigData Prod environment."
  value       = module.rt_bg_prod.route_table_name
}

output "route_table_id" {
  description = "ID of the Route Table for BigData Prod environment."
  value       = module.rt_bg_prod.route_table_id
}

output "route_table_location" {
  description = "Location where the Route Table is deployed."
  value       = data.azurerm_resource_group.rg_bg_prod.location
}

output "associated_vnet_name" {
  description = "Name of the Virtual Network containing the associated subnet."
  value       = data.azurerm_virtual_network.vnet_bg_prod.name
}