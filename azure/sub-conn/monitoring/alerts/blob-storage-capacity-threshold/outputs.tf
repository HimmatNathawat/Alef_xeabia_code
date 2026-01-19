output "blob_capacity_alert_id" {
  description = "The ID of the Blob Storage Capacity Log Analytics Alert"
  value       = module.blob_storage_capacity_alert.blob_capacity_alert_id
}

output "blob_capacity_alert_name" {
  description = "The name of the Blob Storage Capacity Log Analytics Alert"
  value       = module.blob_storage_capacity_alert.blob_capacity_alert_name
}

output "blob_capacity_alert_description" {
  description = "Description of the Blob Storage Capacity Log Analytics Alert"
  value       = module.blob_storage_capacity_alert.blob_capacity_alert_description
}
