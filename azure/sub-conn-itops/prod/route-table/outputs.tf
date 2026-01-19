# ------------------------------------------------------------
# Outputs for ITOPS Conn Prod Route Table and Associations
# ------------------------------------------------------------

# ------------------------------
# Route Table Outputs
# ------------------------------
output "route_table_name" {
  description = "Name of the Route Table for ITOPS Conn Prod environment."
  value       = module.rt_conn_itops_prod.route_table_name
}

output "route_table_id" {
  description = "ID of the Route Table for ITOPS Conn Prod environment."
  value       = module.rt_conn_itops_prod.route_table_id
}

output "route_table_location" {
  description = "Location where the Route Table is deployed."
  value       = data.azurerm_resource_group.rg_conn_itops_prod.location
}

# ------------------------------
# Route Table Associations Outputs
# ------------------------------

# Returns a map of all subnet association IDs
output "subnet_association_ids" {
  description = "Map of all subnet names and their associated Route Table IDs."
  value = {
    for subnet, mod in module.route_association_all :
    subnet => mod.association_id
  }
}

# Returns all associated subnet names
output "associated_subnet_names" {
  description = "List of all subnets associated with the Route Table."
  value       = [for s in data.azurerm_subnet.all : s.name]
}

# Returns the Virtual Network name for reference
output "associated_vnet_name" {
  description = "Name of the Virtual Network containing the associated subnets."
  value       = data.azurerm_virtual_network.vnet_conn_itops_prod.name
}