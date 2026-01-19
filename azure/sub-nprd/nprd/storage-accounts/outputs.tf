# Storage Accounts Configuration Outputs

# Cross-Subscription NPROD Hub DNS Zone Outputs
output "nprod_hub_dns_storage_zone_id" {
  description = "ID of the NPROD hub blob storage private DNS zone"
  value       = data.azurerm_private_dns_zone.nprod_hub_blob_zone.id
}

output "nprod_hub_dns_file_zone_id" {
  description = "ID of the NPROD hub file storage private DNS zone"
  value       = data.azurerm_private_dns_zone.nprod_hub_file_zone.id
}

output "nprod_hub_dns_zone_names" {
  description = "Names of the NPROD hub DNS zones"
  value = {
    blob_zone = data.azurerm_private_dns_zone.nprod_hub_blob_zone.name
    file_zone = data.azurerm_private_dns_zone.nprod_hub_file_zone.name
  }
}

# NPRD Application Storage Account Outputs
output "nprdsaapplication_storage_account_id" {
  description = "ID of the NPRD application storage account"
  value       = module.nprdsaapplication.storage_account_id
}

output "nprdsaapplication_storage_account_name" {
  description = "Name of the NPRD application storage account"
  value       = module.nprdsaapplication.storage_account_name
}

output "nprdsaapplication_primary_blob_endpoint" {
  description = "Primary blob endpoint of the NPRD application storage account"
  value       = module.nprdsaapplication.primary_blob_endpoint
}

output "nprdsaapplication_container_names" {
  description = "Names of containers in the NPRD application storage account"
  value       = module.nprdsaapplication.container_names
}

output "nprdsaapplication_private_endpoint_id" {
  description = "ID of the NPRD application storage account private endpoint"
  value       = module.nprdsaapplication.private_endpoint_ids
}

# NPRD Log Storage Account Outputs
output "nprdsalog_storage_account_id" {
  description = "ID of the NPRD log storage account"
  value       = module.nprdsalog.storage_account_id
}

output "nprdsalog_storage_account_name" {
  description = "Name of the NPRD log storage account"
  value       = module.nprdsalog.storage_account_name
}

output "nprdsalog_primary_blob_endpoint" {
  description = "Primary blob endpoint of the NPRD log storage account"
  value       = module.nprdsalog.primary_blob_endpoint
}

output "nprdsalog_container_names" {
  description = "Names of containers in the NPRD log storage account"
  value       = module.nprdsalog.container_names
}

output "nprdsalog_private_endpoint_id" {
  description = "ID of the NPRD log storage account private endpoint"
  value       = module.nprdsalog.private_endpoint_ids
}

# NPRD Operation Storage Account Outputs
output "nprdsaoperation_storage_account_id" {
  description = "ID of the NPRD operation storage account"
  value       = module.nprdsaoperation.storage_account_id
}

output "nprdsaoperation_storage_account_name" {
  description = "Name of the NPRD operation storage account"
  value       = module.nprdsaoperation.storage_account_name
}

output "nprdsaoperation_primary_blob_endpoint" {
  description = "Primary blob endpoint of the NPRD operation storage account"
  value       = module.nprdsaoperation.primary_blob_endpoint
}

output "nprdsaoperation_container_names" {
  description = "Names of containers in the NPRD operation storage account"
  value       = module.nprdsaoperation.container_names
}

output "nprdsaoperation_private_endpoint_id" {
  description = "ID of the NPRD operation storage account private endpoint"
  value       = module.nprdsaoperation.private_endpoint_ids
}

# NPRD Backup Storage Account Outputs
output "nprdsabackup_storage_account_id" {
  description = "ID of the NPRD backup storage account"
  value       = module.nprdsabackup.storage_account_id
}

output "nprdsabackup_storage_account_name" {
  description = "Name of the NPRD backup storage account"
  value       = module.nprdsabackup.storage_account_name
}

output "nprdsabackup_primary_blob_endpoint" {
  description = "Primary blob endpoint of the NPRD backup storage account"
  value       = module.nprdsabackup.primary_blob_endpoint
}

output "nprdsabackup_container_names" {
  description = "Names of containers in the NPRD backup storage account"
  value       = module.nprdsabackup.container_names
}

output "nprdsabackup_private_endpoint_id" {
  description = "ID of the NPRD backup storage account private endpoint"
  value       = module.nprdsabackup.private_endpoint_ids
}

# NPRD Storage Accounts Summary Output
output "nprd_all_storage_accounts" {
  description = "Summary of all NPRD storage accounts"
  value = {
    nprdsaapplication = {
      name = module.nprdsaapplication.storage_account_name
      containers = module.nprdsaapplication.container_names
      endpoint = module.nprdsaapplication.primary_blob_endpoint
    }
    nprdsalog = {
      name = module.nprdsalog.storage_account_name
      containers = module.nprdsalog.container_names
      endpoint = module.nprdsalog.primary_blob_endpoint
    }
    nprdsaoperation = {
      name = module.nprdsaoperation.storage_account_name
      containers = module.nprdsaoperation.container_names
      endpoint = module.nprdsaoperation.primary_blob_endpoint
    }
    nprdsabackup = {
      name = module.nprdsabackup.storage_account_name
      containers = module.nprdsabackup.container_names
      endpoint = module.nprdsabackup.primary_blob_endpoint
    }
  }
}
