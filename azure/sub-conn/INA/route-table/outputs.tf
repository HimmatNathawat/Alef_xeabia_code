# ------------------------------------------------------------
# Outputs for INA Route Table and Associations
# ------------------------------------------------------------

# Route Table Outputs
output "route_table_name" {
  description = "Name of the Route Table for INA environment."
  value       = module.rt_ina.route_table_name
}

output "route_table_id" {
  description = "ID of the Route Table for INA environment."
  value       = module.rt_ina.route_table_id
}

output "route_table_location" {
  description = "Location where the Route Table is deployed."
  value       = data.azurerm_resource_group.rg_ina.location
}

# Route Table Associations
output "subnet_association_ids" {
  description = "Map of all subnet names and their associated Route Table association IDs."
  value = {
    for subnet, mod in module.route_association_all :
    subnet => mod.association_id
  }
}

output "associated_subnet_names" {
  description = "List of all subnets associated with the Route Table."
  value       = [for s in data.azurerm_subnet.all : s.name]
}

output "associated_vnet_name" {
  description = "Name of the Virtual Network containing the associated subnets."
  value       = data.azurerm_virtual_network.vnet_ina.name
}

# Combined summary (for readability / automation exports)
output "route_association_summary" {
  description = "Detailed mapping of subnet → {association_id, address_prefix}."
  value = {
    for subnet, subnet_data in data.azurerm_subnet.all :
    subnet => {
      association_id = module.route_association_all[subnet].association_id
      address_prefix = subnet_data.address_prefix
    }
  }
}