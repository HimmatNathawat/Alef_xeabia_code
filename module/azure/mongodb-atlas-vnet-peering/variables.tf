# MongoDB Atlas VNet Peering Module Variables
# Based on: https://github.com/mongodb/terraform-provider-mongodbatlas/tree/v2.0.0/examples/mongodbatlas_network_peering/azure
variable "create_network_container" {
  description = "Whether to create a MongoDB Atlas network container"
  type        = bool
  default     = false
}
# MongoDB Atlas Configuration
variable "atlas_project_name" {
  description = "Name of the existing MongoDB Atlas project"
  type        = string
}

variable "atlas_container_id" {
  description = "ID of the existing MongoDB Atlas network container"
  type        = string
}

variable "atlas_org_id" {
  description = "MongoDB Atlas organization ID"
  type        = string
  sensitive   = true
}

variable "atlas_cidr_block" {
  description = "CIDR block for MongoDB Atlas network container"
  type        = string
}

# Azure Configuration
variable "azure_tenant_id" {
  description = "Azure tenant ID"
  type        = string
  sensitive   = true
}

variable "azure_subscription_id" {
  description = "Azure subscription ID"
  type        = string
  sensitive   = true
}

variable "azure_resource_group_name" {
  description = "Azure resource group name"
  type        = string
}

variable "azure_vnet_name" {
  description = "Azure VNet name"
  type        = string
}

# Service Principal Configuration
variable "application_id" {
  description = "Azure AD Application ID (Client ID) for MongoDB Atlas VNet peering"
  type        = string
  default     = "e90a1407-55c3-432d-9cb1-3638900a9d22"
}

variable "create_service_principal" {
  description = "Whether to create a new Azure AD service principal for the application_id. If false, just read the existing service principal."
  type        = bool
  default     = false
}

# Note: azure_location removed as it's not needed for service principal creation

# Database Configuration
variable "create_database_user" {
  description = "Whether to create a database user"
  type        = bool
  default     = false
}

variable "database_username" {
  description = "Database username"
  type        = string
  default     = "atlas-user"
}

variable "database_password" {
  description = "Database password"
  type        = string
  sensitive   = true
  default     = null
}

variable "database_roles" {
  description = "Database roles for the user"
  type = list(object({
    role_name     = string
    database_name = string
  }))
  default = [
    {
      role_name     = "readWrite"
      database_name = "admin"
    }
  ]
}

variable "database_scopes" {
  description = "Database scopes for the user"
  type = list(object({
    name = string
    type = string
  }))
  default = [
    {
      name = "cluster"
      type = "CLUSTER"
    }
  ]
}

# Cluster Configuration
variable "create_atlas_cluster" {
  description = "Whether to create a MongoDB Atlas cluster"
  type        = bool
  default     = false
}

variable "cluster_name" {
  description = "Name of the MongoDB Atlas cluster"
  type        = string
  default     = "atlas-cluster"
}

variable "cluster_instance_size" {
  description = "MongoDB Atlas cluster instance size"
  type        = string
  default     = "M10"
}

variable "backup_enabled" {
  description = "Whether to enable backup"
  type        = bool
  default     = true
}

variable "pit_enabled" {
  description = "Whether to enable point-in-time recovery"
  type        = bool
  default     = true
}

# Tags
variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}
