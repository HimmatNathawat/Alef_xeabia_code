# Storage Accounts Configuration Outputs

# Cross-Subscription NPROD Hub DNS Zone Outputs
output "nprod_hub_dns_storage_zone_id" {
  description = "ID of the NPROD hub blob storage private DNS zone"
  value       = data.azurerm_private_dns_zone.blob_zone.id
}

output "nprod_hub_dns_file_zone_id" {
  description = "ID of the NPROD hub file storage private DNS zone"
  value       = data.azurerm_private_dns_zone.file_zone.id
}

output "nprod_hub_dns_zone_names" {
  description = "Names of the NPROD hub DNS zones"
  value = {
    blob_zone = data.azurerm_private_dns_zone.blob_zone.name
    file_zone = data.azurerm_private_dns_zone.file_zone.name
  }
}

# ibdaa Application Storage Account Outputs
output "ibdaanprd-saapplication_storage_account_id" {
  description = "ID of the ibdaa application storage account"
  value       = module.ibdaanprd-saapplication.storage_account_id
}

output "ibdaanprd-saapplication_storage_account_name" {
  description = "Name of the ibdaa application storage account"
  value       = module.ibdaanprd-saapplication.storage_account_name
}

output "ibdaanprd-saapplication_primary_blob_endpoint" {
  description = "Primary blob endpoint of the ibdaa application storage account"
  value       = module.ibdaanprd-saapplication.primary_blob_endpoint
}

output "ibdaanprd-saapplication_container_names" {
  description = "Names of containers in the ibdaa application storage account"
  value       = module.ibdaanprd-saapplication.container_names
}

output "ibdaanprd-saapplication_private_endpoint_id" {
  description = "ID of the ibdaa application storage account private endpoint"
  value       = module.ibdaanprd-saapplication.private_endpoint_ids
}

# ibdaa Log Storage Account Outputs
output "ibdaanprd_storage_account_id" {
  description = "ID of the ibdaa log storage account"
  value       = module.saloggcc.storage_account_id
}

output "ibdaanprd_storage_account_name" {
  description = "Name of the ibdaa log storage account"
  value       = module.saloggcc.storage_account_name
}

output "ibdaanprd_primary_blob_endpoint" {
  description = "Primary blob endpoint of the ibdaa log storage account"
  value       = module.saloggcc.primary_blob_endpoint
}

output "ibdaanprd_container_names" {
  description = "Names of containers in the ibdaa log storage account"
  value       = module.saloggcc.container_names
}

output "ibdaanprd_private_endpoint_id" {
  description = "ID of the ibdaa log storage account private endpoint"
  value       = module.saloggcc.private_endpoint_ids
}


# ibdaa Backup Storage Account Outputs
output "ibdaanprd-sabackup_storage_account_id" {
  description = "ID of the ibdaa backup storage account"
  value       = module.ibdaanprd-sabackup.storage_account_id
}

output "ibdaanprd-sabackup_storage_account_name" {
  description = "Name of the ibdaa backup storage account"
  value       = module.ibdaanprd-sabackup.storage_account_name
}

output "ibdaanprd-sabackup_primary_blob_endpoint" {
  description = "Primary blob endpoint of the ibdaa backup storage account"
  value       = module.ibdaanprd-sabackup.primary_blob_endpoint
}

output "ibdaanprd-sabackup_container_names" {
  description = "Names of containers in the ibdaa backup storage account"
  value       = module.ibdaanprd-sabackup.container_names
}

output "ibdaanprd-sabackup_private_endpoint_id" {
  description = "ID of the ibdaa backup storage account private endpoint"
  value       = module.ibdaanprd-sabackup.private_endpoint_ids
}

# ibdaa Storage Accounts Summary Output
output "ibdaa_all_storage_accounts" {
  description = "Summary of all ibdaa storage accounts"
  value = {
    ibdaanprd-saapplication = {
      name       = module.ibdaanprd-saapplication.storage_account_name
      containers = module.ibdaanprd-saapplication.container_names
      endpoint   = module.ibdaanprd-saapplication.primary_blob_endpoint
    }
    saloggcc = {
      name       = module.saloggcc.storage_account_name
      containers = module.saloggcc.container_names
      endpoint   = module.saloggcc.primary_blob_endpoint
    }

    ibdaanprd-sabackup = {
      name       = module.ibdaanprd-sabackup.storage_account_name
      containers = module.ibdaanprd-sabackup.container_names
      endpoint   = module.ibdaanprd-sabackup.primary_blob_endpoint
    }
  }
}
