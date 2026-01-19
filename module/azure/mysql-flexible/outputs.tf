# MySQL Flexible Server Module Outputs

output "mysql_server_id" {
  description = "The ID of the MySQL Flexible Server"
  value       = azurerm_mysql_flexible_server.this.id
}

output "mysql_server_name" {
  description = "The name of the MySQL Flexible Server"
  value       = azurerm_mysql_flexible_server.this.name
}

output "mysql_server_fqdn" {
  description = "The FQDN of the MySQL Flexible Server"
  value       = azurerm_mysql_flexible_server.this.fqdn
}

output "mysql_server_public_network_access_enabled" {
  description = "Whether public network access is enabled"
  value       = azurerm_mysql_flexible_server.this.public_network_access_enabled
}

output "mysql_server_replica_capacity" {
  description = "The replica capacity of the MySQL server"
  value       = azurerm_mysql_flexible_server.this.replica_capacity
}

output "mysql_server_version" {
  description = "The version of the MySQL server"
  value       = azurerm_mysql_flexible_server.this.version
}

output "mysql_server_zone" {
  description = "The availability zone of the MySQL server"
  value       = azurerm_mysql_flexible_server.this.zone
}

output "mysql_server_identity" {
  description = "The identity of the MySQL server"
  value       = azurerm_mysql_flexible_server.this.identity
}

output "mysql_user_assigned_identity_id" {
  description = "The ID of the User Assigned Managed Identity for MySQL"
  value       = var.user_assigned_identity_id
}

output "mysql_server_storage" {
  description = "The storage configuration of the MySQL server"
  value = {
    size_gb           = azurerm_mysql_flexible_server.this.storage[0].size_gb
    auto_grow_enabled = azurerm_mysql_flexible_server.this.storage[0].auto_grow_enabled
    io_scaling_enabled = azurerm_mysql_flexible_server.this.storage[0].io_scaling_enabled
    iops              = azurerm_mysql_flexible_server.this.storage[0].iops
  }
}
