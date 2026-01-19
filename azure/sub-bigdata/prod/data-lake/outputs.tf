# Storage Account
output "storage_account_id" {
  description = "The ID of the storage account"
  value       = module.datalake.storage_account_id
}

output "storage_account_name" {
  description = "The name of the storage account"
  value       = module.datalake.storage_account_name
}

output "storage_account_primary_blob_endpoint" {
  description = "The primary blob endpoint of the storage account"
  value       = module.datalake.primary_blob_endpoint
}

output "storage_account_primary_dfs_endpoint" {
  description = "The primary dfs endpoint of the storage account (ADLS Gen2)"
  value       = try(module.datalake.primary_dfs_endpoint, null)
}

# Private Endpoints (if supported by the module)
output "private_endpoint_ids" {
  description = "The IDs of the private endpoints created"
  value       = try(module.datalake.private_endpoint_ids, {})
}

# Individual endpoints
output "blob_private_endpoint_id" {
  description = "Private endpoint ID for blob"
  value       = try(module.datalake.private_endpoint_ids["blob"], null)
}

output "dfs_private_endpoint_id" {
  description = "Private endpoint ID for dfs"
  value       = try(module.datalake.private_endpoint_ids["dfs"], null)
}

output "web_private_endpoint_id" {
  description = "Private endpoint ID for web"
  value       = try(module.datalake.private_endpoint_ids["web"], null)
}
