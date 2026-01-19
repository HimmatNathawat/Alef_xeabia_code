# ------------------------------------------------------------
# Outputs for BigData NonProd Route Table and Associations
# ------------------------------------------------------------

# Route Table Outputs
output "route_table_name" {
  description = "Name of the Route Table for BigData NonProd environment."
  value       = module.bigdata_nprod_rt.route_table_name
}

output "route_table_id" {
  description = "ID of the Route Table for BigData NonProd environment."
  value       = module.bigdata_nprod_rt.route_table_id
}

output "route_table_location" {
  description = "Location where the Route Table is deployed."
  value       = data.azurerm_resource_group.rg_nprd.location
}

# Route Association Outputs
output "subnet_association_id" {
  description = "ID of the Route Table association for subnet-iaas."
  value       = module.iaas_route_association.association_id
}

output "associated_subnet_name" {
  description = "Name of the subnet associated with the Route Table."
  value       = data.azurerm_subnet.iaas_subnet.name
}

output "associated_vnet_name" {
  description = "Name of the Virtual Network containing the associated subnet."
  value       = data.azurerm_virtual_network.nprd_vnet.name
}
