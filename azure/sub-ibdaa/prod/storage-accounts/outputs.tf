# Storage Accounts Configuration Outputs

# Cross-Subscription prod Hub DNS Zone Outputs
output "prod_hub_dns_storage_zone_id" {
  description = "ID of the prod hub blob storage private DNS zone"
  value       = data.azurerm_private_dns_zone.prod_hub_blob_zone.id
}

output "prod_hub_dns_file_zone_id" {
  description = "ID of the prod hub file storage private DNS zone"
  value       = data.azurerm_private_dns_zone.prod_hub_file_zone.id
}

output "prod_hub_dns_zone_names" {
  description = "Names of the prod hub DNS zones"
  value = {
    blob_zone = data.azurerm_private_dns_zone.prod_hub_blob_zone.name
    file_zone = data.azurerm_private_dns_zone.prod_hub_file_zone.name
  }
}

# ibdaa Application Storage Account Outputs
output "ibdaaprod-saapplication_storage_account_id" {
  description = "ID of the ibdaa application storage account"
  value       = module.ibdaaprod-saapplication.storage_account_id
}

output "ibdaaprod-saapplication_storage_account_name" {
  description = "Name of the ibdaa application storage account"
  value       = module.ibdaaprod-saapplication.storage_account_name
}

output "ibdaaprod-saapplication_primary_blob_endpoint" {
  description = "Primary blob endpoint of the ibdaa application storage account"
  value       = module.ibdaaprod-saapplication.primary_blob_endpoint
}

output "ibdaaprod-saapplication_container_names" {
  description = "Names of containers in the ibdaa application storage account"
  value       = module.ibdaaprod-saapplication.container_names
}

output "ibdaaprod-saapplication_private_endpoint_id" {
  description = "ID of the ibdaa application storage account private endpoint"
  value       = module.ibdaaprod-saapplication.private_endpoint_ids
}

# ibdaa Log Storage Account Outputs
output "ibdaaprod-salog_storage_account_id" {
  description = "ID of the ibdaa log storage account"
  value       = module.ibdaaprod-salog.storage_account_id
}

output "ibdaaprod-salog_storage_account_name" {
  description = "Name of the ibdaa log storage account"
  value       = module.ibdaaprod-salog.storage_account_name
}

output "ibdaaprod-salog_primary_blob_endpoint" {
  description = "Primary blob endpoint of the ibdaa log storage account"
  value       = module.ibdaaprod-salog.primary_blob_endpoint
}

output "ibdaaprod-salog_container_names" {
  description = "Names of containers in the ibdaa log storage account"
  value       = module.ibdaaprod-salog.container_names
}

output "ibdaaprod-salog_private_endpoint_id" {
  description = "ID of the ibdaa log storage account private endpoint"
  value       = module.ibdaaprod-salog.private_endpoint_ids
}


# ibdaa Backup Storage Account Outputs
output "ibdaaprod-sabackup_storage_account_id" {
  description = "ID of the ibdaa backup storage account"
  value       = module.ibdaaprod-sabackup.storage_account_id
}

output "ibdaaprod-sabackup_storage_account_name" {
  description = "Name of the ibdaa backup storage account"
  value       = module.ibdaaprod-sabackup.storage_account_name
}

output "ibdaaprod-sabackup_primary_blob_endpoint" {
  description = "Primary blob endpoint of the ibdaa backup storage account"
  value       = module.ibdaaprod-sabackup.primary_blob_endpoint
}

output "ibdaaprod-sabackup_container_names" {
  description = "Names of containers in the ibdaa backup storage account"
  value       = module.ibdaaprod-sabackup.container_names
}

output "ibdaaprod-sabackup_private_endpoint_id" {
  description = "ID of the ibdaa backup storage account private endpoint"
  value       = module.ibdaaprod-sabackup.private_endpoint_ids
}

# ibdaa Storage Accounts Summary Output
output "ibdaa_all_storage_accounts" {
  description = "Summary of all ibdaa storage accounts"
  value = {
    ibdaaprod-saapplication = {
      name       = module.ibdaaprod-saapplication.storage_account_name
      containers = module.ibdaaprod-saapplication.container_names
      endpoint   = module.ibdaaprod-saapplication.primary_blob_endpoint
    }
    ibdaaprod-salog = {
      name       = module.ibdaaprod-salog.storage_account_name
      containers = module.ibdaaprod-salog.container_names
      endpoint   = module.ibdaaprod-salog.primary_blob_endpoint
    }

    ibdaaprod-sabackup = {
      name       = module.ibdaaprod-sabackup.storage_account_name
      containers = module.ibdaaprod-sabackup.container_names
      endpoint   = module.ibdaaprod-sabackup.primary_blob_endpoint
    }
  }
}
