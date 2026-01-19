# PostgreSQL Flexible Server Outputs

output "postgres_server_id" {
  description = "The ID of the PostgreSQL Flexible Server"
  value       = module.nprod_postgres.postgres_server_id
}

output "postgres_server_name" {
  description = "The name of the PostgreSQL Flexible Server"
  value       = module.nprod_postgres.postgres_server_name
}

output "postgres_server_fqdn" {
  description = "The FQDN of the PostgreSQL Flexible Server"
  value       = module.nprod_postgres.postgres_server_fqdn
}

output "postgres_server_version" {
  description = "The version of the PostgreSQL Flexible Server"
  value       = module.nprod_postgres.postgres_server_version
}

output "postgres_server_sku_name" {
  description = "The SKU name of the PostgreSQL Flexible Server"
  value       = module.nprod_postgres.postgres_server_sku_name
}

output "postgres_server_location" {
  description = "The location of the PostgreSQL Flexible Server"
  value       = module.nprod_postgres.postgres_server_location
}

output "postgres_server_administrator_login" {
  description = "The administrator login of the PostgreSQL Flexible Server"
  value       = module.nprod_postgres.postgres_server_administrator_login
}

output "postgres_server_storage_mb" {
  description = "The storage size in MB of the PostgreSQL Flexible Server"
  value       = module.nprod_postgres.postgres_server_storage_mb
}

output "postgres_server_backup_retention_days" {
  description = "The backup retention days of the PostgreSQL Flexible Server"
  value       = module.nprod_postgres.postgres_server_backup_retention_days
}

output "postgres_server_high_availability" {
  description = "The high availability configuration of the PostgreSQL Flexible Server"
  value       = module.nprod_postgres.postgres_server_high_availability
}

output "postgres_server_connection_info" {
  description = "Connection information for the PostgreSQL server"
  value       = module.nprod_postgres.postgres_server_connection_info
  sensitive   = true
}



