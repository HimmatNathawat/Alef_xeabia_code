# Storage Account Module Outputs

output "storage_account_id" {
  description = "ID of the storage account"
  value       = azurerm_storage_account.storage_account.id
}

output "storage_account_name" {
  description = "Name of the storage account"
  value       = azurerm_storage_account.storage_account.name
}

output "primary_access_key" {
  description = "Primary access key of the storage account"
  value       = azurerm_storage_account.storage_account.primary_access_key
  sensitive   = true
}

output "primary_connection_string" {
  description = "Primary connection string of the storage account"
  value       = azurerm_storage_account.storage_account.primary_connection_string
  sensitive   = true
}

output "primary_blob_endpoint" {
  description = "Primary blob endpoint of the storage account"
  value       = azurerm_storage_account.storage_account.primary_blob_endpoint
}

output "primary_dfs_endpoint" {
  description = "Primary DFS endpoint of the storage account"
  value       = azurerm_storage_account.storage_account.primary_dfs_endpoint
}

output "primary_web_endpoint" {
  description = "Primary web endpoint of the storage account (static website)"
  value       = var.enable_static_website ? azurerm_storage_account.storage_account.primary_web_endpoint : null
}

output "secondary_web_endpoint" {
  description = "Secondary web endpoint of the storage account (static website)"
  value       = var.enable_static_website ? azurerm_storage_account.storage_account.secondary_web_endpoint : null
}

output "container_names" {
  description = "Names of the created containers"
  value       = [for container in azurerm_storage_container.containers : container.name]
}

output "container_ids" {
  description = "IDs of the created containers"
  value       = { for k, v in azurerm_storage_container.containers : k => v.id }
}

# Private Endpoint Outputs
output "private_endpoint_ids" {
  description = "IDs of the private endpoints"
  value       = var.create_private_endpoint ? module.private_endpoint[0].blob_private_endpoint_id : null
}

output "private_endpoint_fqdns" {
  description = "FQDNs of the private endpoints"
  value       = var.create_private_endpoint ? module.private_endpoint[0].blob_private_endpoint_fqdn : null
}
