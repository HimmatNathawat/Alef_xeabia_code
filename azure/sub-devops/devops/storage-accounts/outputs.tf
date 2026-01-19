# NPROD Flow Logs Storage Account Outputs
output "salogcontnprod_id" {
  description = "ID of the NPROD flow logs storage account"
  value       = module.salogcontnprod.storage_account_id
}

output "salogcontnprod_name" {
  description = "Name of the NPROD flow logs storage account"
  value       = module.salogcontnprod.storage_account_name
}

output "salogcontnprod_blob_endpoint" {
  description = "Primary blob endpoint for NPROD storage"
  value       = module.salogcontnprod.primary_blob_endpoint
}

# PROD Flow Logs Storage Account Outputs
output "salogcontprod_id" {
  description = "ID of the PROD flow logs storage account"
  value       = module.salogcontprod.storage_account_id
}

output "salogcontprod_name" {
  description = "Name of the PROD flow logs storage account"
  value       = module.salogcontprod.storage_account_name
}

output "salogcontprod_blob_endpoint" {
  description = "Primary blob endpoint for PROD storage"
  value       = module.salogcontprod.primary_blob_endpoint
}

