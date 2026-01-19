# Storage Accounts Configuration Outputs

# Cross-Subscription QA Hub DNS Zone Outputs
output "qa_hub_dns_storage_zone_id" {
  description = "ID of the QA hub blob storage private DNS zone"
  value       = data.azurerm_private_dns_zone.qa_hub_blob_zone.id
}

output "qa_hub_dns_file_zone_id" {
  description = "ID of the QA hub file storage private DNS zone"
  value       = data.azurerm_private_dns_zone.qa_hub_file_zone.id
}

output "qa_hub_dns_zone_names" {
  description = "Names of the QA hub DNS zones"
  value = {
    blob_zone = data.azurerm_private_dns_zone.qa_hub_blob_zone.name
    file_zone = data.azurerm_private_dns_zone.qa_hub_file_zone.name
  }
}

# QA Log Storage Account (salogqa) Outputs
output "salogqa_storage_account_id" {
  description = "ID of the QA log storage account"
  value       = module.salogqa.storage_account_id
}

output "salogqa_storage_account_name" {
  description = "Name of the QA log storage account"
  value       = module.salogqa.storage_account_name
}

output "salogqa_primary_blob_endpoint" {
  description = "Primary blob endpoint of the QA log storage account"
  value       = module.salogqa.primary_blob_endpoint
}

output "salogqa_container_names" {
  description = "Names of containers in the QA log storage account"
  value       = module.salogqa.container_names
}

output "salogqa_private_endpoint_id" {
  description = "ID of the QA log storage account private endpoint"
  value       = module.salogqa.private_endpoint_ids
}

# QA Application Storage Account Outputs
output "saqaapplication_storage_account_id" {
  description = "ID of the QA application storage account"
  value       = module.saqaapplication.storage_account_id
}

output "saqaapplication_storage_account_name" {
  description = "Name of the QA application storage account"
  value       = module.saqaapplication.storage_account_name
}

output "saqaapplication_primary_blob_endpoint" {
  description = "Primary blob endpoint of the QA application storage account"
  value       = module.saqaapplication.primary_blob_endpoint
}

output "saqaapplication_container_names" {
  description = "Names of containers in the QA application storage account"
  value       = module.saqaapplication.container_names
}

output "saqaapplication_private_endpoint_id" {
  description = "ID of the QA application storage account private endpoint"
  value       = module.saqaapplication.private_endpoint_ids
}

# QA Logs Storage Account Outputs
output "saqalogs_storage_account_id" {
  description = "ID of the QA logs storage account"
  value       = module.saqalogs.storage_account_id
}

output "saqalogs_storage_account_name" {
  description = "Name of the QA logs storage account"
  value       = module.saqalogs.storage_account_name
}

output "saqalogs_primary_blob_endpoint" {
  description = "Primary blob endpoint of the QA logs storage account"
  value       = module.saqalogs.primary_blob_endpoint
}

output "saqalogs_container_names" {
  description = "Names of containers in the QA logs storage account"
  value       = module.saqalogs.container_names
}

output "saqalogs_private_endpoint_id" {
  description = "ID of the QA logs storage account private endpoint"
  value       = module.saqalogs.private_endpoint_ids
}

# QA Operation Storage Account Outputs
output "saqaoperation_storage_account_id" {
  description = "ID of the QA operation storage account"
  value       = module.saqaoperation.storage_account_id
}

output "saqaoperation_storage_account_name" {
  description = "Name of the QA operation storage account"
  value       = module.saqaoperation.storage_account_name
}

output "saqaoperation_primary_blob_endpoint" {
  description = "Primary blob endpoint of the QA operation storage account"
  value       = module.saqaoperation.primary_blob_endpoint
}

output "saqaoperation_container_names" {
  description = "Names of containers in the QA operation storage account"
  value       = module.saqaoperation.container_names
}

output "saqaoperation_private_endpoint_id" {
  description = "ID of the QA operation storage account private endpoint"
  value       = module.saqaoperation.private_endpoint_ids
}

# QA Backup Storage Account Outputs
output "saqabackup_storage_account_id" {
  description = "ID of the QA backup storage account"
  value       = module.saqabackup.storage_account_id
}

output "saqabackup_storage_account_name" {
  description = "Name of the QA backup storage account"
  value       = module.saqabackup.storage_account_name
}

output "saqabackup_primary_blob_endpoint" {
  description = "Primary blob endpoint of the QA backup storage account"
  value       = module.saqabackup.primary_blob_endpoint
}

output "saqabackup_container_names" {
  description = "Names of containers in the QA backup storage account"
  value       = module.saqabackup.container_names
}

output "saqabackup_private_endpoint_id" {
  description = "ID of the QA backup storage account private endpoint"
  value       = module.saqabackup.private_endpoint_ids
}

# QA Storage Accounts Summary Output
output "qa_all_storage_accounts" {
  description = "Summary of all QA storage accounts"
  value = {
    salogqa = {
      name = module.salogqa.storage_account_name
      containers = module.salogqa.container_names
      endpoint = module.salogqa.primary_blob_endpoint
      purpose = "VNet Flow Logs"
    }
    saqaapplication = {
      name = module.saqaapplication.storage_account_name
      containers = module.saqaapplication.container_names
      endpoint = module.saqaapplication.primary_blob_endpoint
      purpose = "Application Storage"
    }
    saqalogs = {
      name = module.saqalogs.storage_account_name
      containers = module.saqalogs.container_names
      endpoint = module.saqalogs.primary_blob_endpoint
      purpose = "Logs Storage"
    }
    saqaoperation = {
      name = module.saqaoperation.storage_account_name
      containers = module.saqaoperation.container_names
      endpoint = module.saqaoperation.primary_blob_endpoint
      purpose = "Operation Storage"
    }
    saqabackup = {
      name = module.saqabackup.storage_account_name
      containers = module.saqabackup.container_names
      endpoint = module.saqabackup.primary_blob_endpoint
      purpose = "Backup Storage"
    }
  }
}
