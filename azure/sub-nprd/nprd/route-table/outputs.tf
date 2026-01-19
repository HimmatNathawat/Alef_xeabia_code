# Outputs for NPRD Route Table Configuration

output "route_table_id" {
  description = "The ID of the created route table"
  value       = module.nprd_rt.route_table_id
}

output "route_table_name" {
  description = "The name of the created route table"
  value       = module.nprd_rt.route_table_name
}

output "route_association_ids" {
  description = "Map of route table association IDs by subnet name"
  value = {
    for subnet_name, association in module.route_association_all : subnet_name => association.association_id
  }
}

output "subnet_ids" {
  description = "Map of subnet IDs by subnet name"
  value = {
    for subnet_name, subnet in data.azurerm_subnet.all : subnet_name => subnet.id
  }
}
