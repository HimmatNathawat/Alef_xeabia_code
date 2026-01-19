output "saloggcc_storage_account_id" {
  description = "ID of the storage account"
  value       = module.saloggcc.storage_account_id
}

output "saloggcc_storage_account_name" {
  description = "Name of the storage account"
  value       = module.saloggcc.storage_account_name
}

output "saloggcc_primary_blob_endpoint" {
  description = "Primary blob endpoint"
  value       = module.saloggcc.primary_blob_endpoint
}

output "saloggcc_primary_dfs_endpoint" {
  description = "Primary DFS endpoint"
  value       = module.saloggcc.primary_dfs_endpoint
}

output "saloggcc_container_names" {
  description = "List of container names"
  value       = module.saloggcc.container_names
}

output "saloggcc_container_ids" {
  description = "IDs of the created containers"
  value       = module.saloggcc.container_ids
}

output "saloggcc_private_endpoint_ids" {
  description = "Private endpoint IDs"
  value       = module.saloggcc.private_endpoint_ids
}

output "saloggcc_private_endpoint_fqdns" {
  description = "Private endpoint FQDNs"
  value       = module.saloggcc.private_endpoint_fqdns
}

# ...................................application..................

output "saapplication_storage_account_id" {
  value = module.gcc-saapplication.storage_account_id
}

output "saapplication_storage_account_name" {
  value = module.gcc-saapplication.storage_account_name
}

output "saapplication_primary_blob_endpoint" {
  value = module.gcc-saapplication.primary_blob_endpoint
}

output "saapplication_primary_dfs_endpoint" {
  value = module.gcc-saapplication.primary_dfs_endpoint
}

output "saapplication_container_names" {
  value = module.gcc-saapplication.container_names
}

output "saapplication_container_ids" {
  value = module.gcc-saapplication.container_ids
}

output "saapplication_private_endpoint_ids" {
  value = module.gcc-saapplication.private_endpoint_ids
}

output "saapplication_private_endpoint_fqdns" {
  value = module.gcc-saapplication.private_endpoint_fqdns
}


# >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> backlog........................

output "sabackup_storage_account_id" {
  value = module.gcc-sabackup.storage_account_id
}

output "sabackup_storage_account_name" {
  value = module.gcc-sabackup.storage_account_name
}

output "sabackup_primary_blob_endpoint" {
  value = module.gcc-sabackup.primary_blob_endpoint
}

output "sabackup_primary_dfs_endpoint" {
  value = module.gcc-sabackup.primary_dfs_endpoint
}

output "sabackup_container_names" {
  value = module.gcc-sabackup.container_names
}

output "sabackup_container_ids" {
  value = module.gcc-sabackup.container_ids
}

output "sabackup_private_endpoint_ids" {
  value = module.gcc-sabackup.private_endpoint_ids
}

output "sabackup_private_endpoint_fqdns" {
  value = module.gcc-sabackup.private_endpoint_fqdns
}


# >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>> Funcation app........................

output "safunctionapp_storage_account_id" {
  value = module.gcc-safunctionapp.storage_account_id
}

output "safunctionapp_storage_account_name" {
  value = module.gcc-safunctionapp.storage_account_name
}

output "safunctionapp_primary_blob_endpoint" {
  value = module.gcc-safunctionapp.primary_blob_endpoint
}

output "safunctionapp_primary_dfs_endpoint" {
  value = module.gcc-safunctionapp.primary_dfs_endpoint
}

output "safunctionapp_container_names" {
  value = module.gcc-safunctionapp.container_names
}

output "safunctionapp_container_ids" {
  value = module.gcc-safunctionapp.container_ids
}

output "safunctionapp_private_endpoint_ids" {
  value = module.gcc-safunctionapp.private_endpoint_ids
}

output "safunctionapp_private_endpoint_fqdns" {
  value = module.gcc-safunctionapp.private_endpoint_fqdns
}
