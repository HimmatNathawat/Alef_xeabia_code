# MongoDB Atlas VNet Peering Outputs
# Based on: https://github.com/mongodb/terraform-provider-mongodbatlas/tree/v2.0.0/examples/mongodbatlas_network_peering/azure

# MongoDB Atlas Project
output "atlas_project_id" {
  description = "MongoDB Atlas project ID"
  value       = module.mongodb_atlas_vnet_peering.atlas_project_id
}

output "atlas_project_name" {
  description = "MongoDB Atlas project name"
  value       = module.mongodb_atlas_vnet_peering.atlas_project_name
}

# MongoDB Atlas Network Container
output "atlas_container_id" {
  description = "MongoDB Atlas network container ID"
  value       = module.mongodb_atlas_vnet_peering.atlas_container_id
}

output "atlas_cidr_block" {
  description = "MongoDB Atlas CIDR block"
  value       = module.mongodb_atlas_vnet_peering.atlas_cidr_block
}

# MongoDB Atlas Network Peering
output "atlas_peering_id" {
  description = "MongoDB Atlas network peering ID"
  value       = module.mongodb_atlas_vnet_peering.atlas_peering_id
}

output "atlas_peering_connection_id" {
  description = "MongoDB Atlas network peering connection ID"
  value       = module.mongodb_atlas_vnet_peering.atlas_peering_connection_id
}

output "atlas_peering_status" {
  description = "MongoDB Atlas network peering status"
  value       = module.mongodb_atlas_vnet_peering.atlas_peering_status
}

# Service Principal
output "service_principal_id" {
  description = "Service Principal ID"
  value       = module.mongodb_atlas_vnet_peering.service_principal_id
}

output "service_principal_application_id" {
  description = "Service Principal Application ID (Client ID)"
  value       = module.mongodb_atlas_vnet_peering.service_principal_application_id
}

# Note: Database user and cluster outputs removed as they are not managed by this module

# Network Information
output "vnet_name" {
  description = "Azure VNet name"
  value       = data.azurerm_virtual_network.vnet.name
}

output "vnet_id" {
  description = "Azure VNet ID"
  value       = data.azurerm_virtual_network.vnet.id
}

# Summary
output "peering_summary" {
  description = "Summary of all peering configurations"
  value       = module.mongodb_atlas_vnet_peering.peering_summary
}