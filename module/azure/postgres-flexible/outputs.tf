# PostgreSQL Flexible Server Module Outputs

output "postgres_server_id" {
  description = "The ID of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.id
}

output "postgres_server_name" {
  description = "The name of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.name
}

output "postgres_server_fqdn" {
  description = "The FQDN of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.fqdn
}

output "postgres_server_version" {
  description = "The version of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.version
}

output "postgres_server_sku_name" {
  description = "The SKU name of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.sku_name
}

output "postgres_server_location" {
  description = "The location of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.location
}

output "postgres_server_resource_group_name" {
  description = "The resource group name of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.resource_group_name
}

output "postgres_server_administrator_login" {
  description = "The administrator login of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.administrator_login
}

output "postgres_server_storage_mb" {
  description = "The storage size in MB of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.storage_mb
}

output "postgres_server_backup_retention_days" {
  description = "The backup retention days of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.backup_retention_days
}

output "postgres_server_high_availability" {
  description = "The high availability configuration of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.high_availability
}

output "postgres_server_private_dns_zone_id" {
  description = "The private DNS zone ID of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.private_dns_zone_id
}

output "postgres_server_delegated_subnet_id" {
  description = "The delegated subnet ID of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.this.delegated_subnet_id
}

output "postgres_server_connection_info" {
  description = "Connection information for the PostgreSQL server"
  value = {
    host     = azurerm_postgresql_flexible_server.this.fqdn
    port     = 5432
    database = "postgres"
    username = azurerm_postgresql_flexible_server.this.administrator_login
  }
  sensitive = true
}
