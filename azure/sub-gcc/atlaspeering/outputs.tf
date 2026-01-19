# MongoDB Atlas VNet Peering Outputs
# Based on: https://github.com/mongodb/terraform-provider-mongodbatlas/tree/v2.0.0/examples/mongodbatlas_network_peering/azure

# MongoDB Atlas Project
output "atlas_project_id" {
  description = "MongoDB Atlas project ID per deployment"
  value = {
    demo    = module.mongodb_atlas_vnet_peering_demo.atlas_project_id
    schools = module.mongodb_atlas_vnet_peering_schools.atlas_project_id
  }
}

output "atlas_project_name" {
  description = "MongoDB Atlas project name per deployment"
  value = {
    demo    = module.mongodb_atlas_vnet_peering_demo.atlas_project_name
    schools = module.mongodb_atlas_vnet_peering_schools.atlas_project_name
  }
}

# MongoDB Atlas Network Container
output "atlas_container_id" {
  description = "MongoDB Atlas network container ID per deployment"
  value = {
    demo    = module.mongodb_atlas_vnet_peering_demo.atlas_container_id
    schools = module.mongodb_atlas_vnet_peering_schools.atlas_container_id
  }
}

output "atlas_cidr_block" {
  description = "MongoDB Atlas CIDR block per deployment"
  value = {
    demo    = module.mongodb_atlas_vnet_peering_demo.atlas_cidr_block
    schools = module.mongodb_atlas_vnet_peering_schools.atlas_cidr_block
  }
}

# MongoDB Atlas Network Peering
output "atlas_peering_id" {
  description = "MongoDB Atlas network peering ID per deployment"
  value = {
    demo    = module.mongodb_atlas_vnet_peering_demo.atlas_peering_id
    schools = module.mongodb_atlas_vnet_peering_schools.atlas_peering_id
  }
}

output "atlas_peering_connection_id" {
  description = "MongoDB Atlas network peering connection ID per deployment"
  value = {
    demo    = module.mongodb_atlas_vnet_peering_demo.atlas_peering_connection_id
    schools = module.mongodb_atlas_vnet_peering_schools.atlas_peering_connection_id
  }
}

output "atlas_peering_status" {
  description = "MongoDB Atlas network peering status per deployment"
  value = {
    demo    = module.mongodb_atlas_vnet_peering_demo.atlas_peering_status
    schools = module.mongodb_atlas_vnet_peering_schools.atlas_peering_status
  }
}

# Service Principal
output "service_principal_id" {
  description = "Service Principal ID per deployment"
  value = {
    demo    = module.mongodb_atlas_vnet_peering_demo.service_principal_id
    schools = module.mongodb_atlas_vnet_peering_schools.service_principal_id
  }
}

output "service_principal_application_id" {
  description = "Service Principal Application ID (Client ID) per deployment"
  value = {
    demo    = module.mongodb_atlas_vnet_peering_demo.service_principal_application_id
    schools = module.mongodb_atlas_vnet_peering_schools.service_principal_application_id
  }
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
  value = {
    demo    = module.mongodb_atlas_vnet_peering_demo.peering_summary
    schools = module.mongodb_atlas_vnet_peering_schools.peering_summary
  }
}