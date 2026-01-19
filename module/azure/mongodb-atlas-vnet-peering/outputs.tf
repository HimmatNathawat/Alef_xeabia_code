# MongoDB Atlas VNet Peering Module Outputs
# Based on: https://github.com/mongodb/terraform-provider-mongodbatlas/tree/v2.0.0/examples/mongodbatlas_network_peering/azure

# MongoDB Atlas Project
output "atlas_project_id" {
  description = "MongoDB Atlas project ID"
  value       = data.mongodbatlas_project.atlas_project.id
}

output "atlas_project_name" {
  description = "MongoDB Atlas project name"
  value       = data.mongodbatlas_project.atlas_project.name
}

# MongoDB Atlas Network Container
output "atlas_container_id" {
  description = "MongoDB Atlas network container ID"
  value       = var.create_network_container ? mongodbatlas_network_container.network_container[0].id : var.atlas_container_id
}

output "atlas_cidr_block" {
  description = "MongoDB Atlas CIDR block"
  value       = var.atlas_cidr_block
}

# MongoDB Atlas Network Peering
output "atlas_peering_id" {
  description = "MongoDB Atlas network peering ID"
  value       = mongodbatlas_network_peering.atlas_peering.id
}

output "atlas_peering_connection_id" {
  description = "MongoDB Atlas network peering connection ID"
  value       = mongodbatlas_network_peering.atlas_peering.connection_id
}

output "atlas_peering_status" {
  description = "MongoDB Atlas network peering status"
  value       = mongodbatlas_network_peering.atlas_peering.status
}

# Service Principal Outputs
output "service_principal_id" {
  description = "Service Principal ID"
  value       = local.atlas_sp_object_id
}

output "service_principal_application_id" {
  description = "Service Principal Application ID (Client ID)"
  value       =  var.application_id
}

# Note: User Assigned Identity outputs removed as they are not needed per MongoDB Atlas documentation

# MongoDB Atlas Database User
// Removed database user outputs (not managed by this module)

# MongoDB Atlas Cluster
// Removed cluster outputs (not managed by this module)

# Summary
output "peering_summary" {
  description = "Summary of MongoDB Atlas peering configuration"
  value = {
    atlas_project = {
      id   = data.mongodbatlas_project.atlas_project.id
      name = data.mongodbatlas_project.atlas_project.name
    }
    atlas_container = {
      id           = (var.create_network_container ? mongodbatlas_network_container.network_container[0].id : var.atlas_container_id)
      cidr_block   = var.atlas_cidr_block
    }
    atlas_peering = {
      id           = mongodbatlas_network_peering.atlas_peering.id
      connection_id = mongodbatlas_network_peering.atlas_peering.connection_id
      status       = mongodbatlas_network_peering.atlas_peering.status
    }
  }
}
