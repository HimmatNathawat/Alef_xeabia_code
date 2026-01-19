# Storage Account basic outputs
output "salogbgprod_id" {
  description = "The ID of the PROD log storage account."
  value       = module.storage_accounts["salogbgprod"].storage_account_id
}

output "salogbgprod_name" {
  description = "The name of the PROD log storage account."
  value       = module.storage_accounts["salogbgprod"].storage_account_name
}

output "salogbgprod_primary_blob_endpoint" {
  description = "Primary blob endpoint of the storage account."
  value       = module.storage_accounts["salogbgprod"].primary_blob_endpoint
}

# Containers created for logs
output "salogbgprod_container_names" {
  description = "List of created containers inside the log storage account."
  value       = module.storage_accounts["salogbgprod"].container_names
}
