# -------------------------------
# PostgreSQL Primary Server Outputs
# -------------------------------

output "postgres_primary_id" {
  description = "The ID of the primary PostgreSQL Flexible Server"
  value       = module.gcc_postgres_primary.postgres_server_id
}

output "postgres_primary_name" {
  description = "The name of the primary PostgreSQL Flexible Server"
  value       = module.gcc_postgres_primary.postgres_server_name
}

output "postgres_primary_fqdn" {
  description = "The fully qualified domain name (FQDN) of the primary PostgreSQL Flexible Server"
  value       = module.gcc_postgres_primary.postgres_server_fqdn
}

output "postgres_primary_version" {
  description = "The PostgreSQL engine version of the primary server"
  value       = module.gcc_postgres_primary.postgres_server_version
}

output "postgres_primary_sku_name" {
  description = "The SKU of the primary PostgreSQL Flexible Server"
  value       = module.gcc_postgres_primary.postgres_server_sku_name
}

output "postgres_primary_location" {
  description = "The Azure region where the primary PostgreSQL server is deployed"
  value       = module.gcc_postgres_primary.postgres_server_location
}

output "postgres_primary_admin_login" {
  description = "Administrator login name for the primary PostgreSQL Flexible Server"
  value       = module.gcc_postgres_primary.postgres_server_administrator_login
}

output "postgres_primary_storage_mb" {
  description = "Allocated storage for the primary PostgreSQL Flexible Server in MB"
  value       = module.gcc_postgres_primary.postgres_server_storage_mb
}

output "postgres_primary_backup_retention" {
  description = "Backup retention period (in days) for the primary PostgreSQL Flexible Server"
  value       = module.gcc_postgres_primary.postgres_server_backup_retention_days
}

output "postgres_primary_high_availability" {
  description = "High availability configuration of the primary PostgreSQL Flexible Server"
  value       = module.gcc_postgres_primary.postgres_server_high_availability
}

output "postgres_primary_connection_info" {
  description = "Connection information for the primary PostgreSQL Flexible Server"
  value       = module.gcc_postgres_primary.postgres_server_connection_info
  sensitive   = true
}


# -------------------------------
# PostgreSQL Replica Server Outputs
# -------------------------------

output "postgres_replica_id" {
  description = "The ID of the PostgreSQL Flexible Server replica"
  value       = module.gcc_postgres_ha_replica.postgres_server_id
}

output "postgres_replica_name" {
  description = "The name of the PostgreSQL replica Flexible Server"
  value       = module.gcc_postgres_ha_replica.postgres_server_name
}

output "postgres_replica_fqdn" {
  description = "The fully qualified domain name (FQDN) of the replica PostgreSQL Flexible Server"
  value       = module.gcc_postgres_ha_replica.postgres_server_fqdn
}

output "postgres_replica_version" {
  description = "The PostgreSQL engine version of the replica server"
  value       = module.gcc_postgres_ha_replica.postgres_server_version
}

output "postgres_replica_sku_name" {
  description = "The SKU of the replica PostgreSQL Flexible Server"
  value       = module.gcc_postgres_ha_replica.postgres_server_sku_name
}

output "postgres_replica_location" {
  description = "The Azure region where the replica PostgreSQL server is deployed"
  value       = module.gcc_postgres_ha_replica.postgres_server_location
}

output "postgres_replica_admin_login" {
  description = "Administrator login name for the replica PostgreSQL Flexible Server"
  value       = module.gcc_postgres_ha_replica.postgres_server_administrator_login
}

output "postgres_replica_storage_mb" {
  description = "Allocated storage for the PostgreSQL replica Flexible Server in MB"
  value       = module.gcc_postgres_ha_replica.postgres_server_storage_mb
}

output "postgres_replica_backup_retention" {
  description = "Backup retention period (in days) for the PostgreSQL replica Flexible Server"
  value       = module.gcc_postgres_ha_replica.postgres_server_backup_retention_days
}

output "postgres_replica_high_availability" {
  description = "High availability configuration of the PostgreSQL replica Flexible Server"
  value       = module.gcc_postgres_ha_replica.postgres_server_high_availability
}

output "postgres_replica_connection_info" {
  description = "Connection information for the replica PostgreSQL Flexible Server"
  value       = module.gcc_postgres_ha_replica.postgres_server_connection_info
  sensitive   = true
}
