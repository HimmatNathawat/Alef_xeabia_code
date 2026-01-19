# ----------------------------------------------------------
# PRIMARY MYSQL OUTPUTS
# ----------------------------------------------------------

output "mysql_primary_server_id" {
  description = "Primary MySQL Server ID"
  value       = module.gcc_mysql_primary.mysql_server_id
}

output "mysql_primary_server_name" {
  description = "Primary MySQL Server Name"
  value       = module.gcc_mysql_primary.mysql_server_name
}

output "mysql_primary_server_fqdn" {
  description = "Primary MySQL Server FQDN"
  value       = module.gcc_mysql_primary.mysql_server_fqdn
}

output "mysql_primary_server_version" {
  description = "Primary MySQL Server Version"
  value       = module.gcc_mysql_primary.mysql_server_version
}

output "mysql_primary_server_zone" {
  description = "Primary MySQL Availability Zone"
  value       = module.gcc_mysql_primary.mysql_server_zone
}

output "mysql_primary_storage_config" {
  description = "Primary MySQL Storage Configuration"
  value       = module.gcc_mysql_primary.mysql_server_storage
}

# ----------------------------------------------------------
# REPLICA 1 OUTPUTS
# ----------------------------------------------------------

output "mysql_replica_1_server_id" {
  description = "Replica 1 MySQL Server ID"
  value       = module.gcc_mysql_replica_1.mysql_server_id
}

output "mysql_replica_1_server_name" {
  description = "Replica 1 MySQL Server Name"
  value       = module.gcc_mysql_replica_1.mysql_server_name
}

output "mysql_replica_1_server_fqdn" {
  description = "Replica 1 MySQL Server FQDN"
  value       = module.gcc_mysql_replica_1.mysql_server_fqdn
}

output "mysql_replica_1_server_zone" {
  description = "Replica 1 MySQL Availability Zone"
  value       = module.gcc_mysql_replica_1.mysql_server_zone
}

# ----------------------------------------------------------
# REPLICA 2 OUTPUTS
# ----------------------------------------------------------

output "mysql_replica_2_server_id" {
  description = "Replica 2 MySQL Server ID"
  value       = module.gcc_mysql_replica_2.mysql_server_id
}

output "mysql_replica_2_server_name" {
  description = "Replica 2 MySQL Server Name"
  value       = module.gcc_mysql_replica_2.mysql_server_name
}

output "mysql_replica_2_server_fqdn" {
  description = "Replica 2 MySQL Server FQDN"
  value       = module.gcc_mysql_replica_2.mysql_server_fqdn
}

output "mysql_replica_2_server_zone" {
  description = "Replica 2 MySQL Availability Zone"
  value       = module.gcc_mysql_replica_2.mysql_server_zone
}
