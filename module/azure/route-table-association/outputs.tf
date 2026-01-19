# Azure Route Table Association Module Outputs

output "association_id" {
  description = "ID of the route table association"
  value       = var.create_association ? azurerm_subnet_route_table_association.association[0].id : null
}

output "subnet_id" {
  description = "ID of the subnet that was associated"
  value       = var.create_association ? azurerm_subnet_route_table_association.association[0].subnet_id : null
}

output "route_table_id" {
  description = "ID of the route table that was associated"
  value       = var.create_association ? azurerm_subnet_route_table_association.association[0].route_table_id : null
}
