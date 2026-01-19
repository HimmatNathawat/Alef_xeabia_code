# MySQL Flexible Server Outputs

output "mysql_server_id" {
  description = "The ID of the MySQL Flexible Server"
  value       = module.ibdaaprod_mysql-2.mysql_server_id
}

output "mysql_server_name" {
  description = "The name of the MySQL Flexible Server"
  value       = module.ibdaaprod_mysql-2.mysql_server_name
}

output "mysql_server_fqdn" {
  description = "The FQDN of the MySQL Flexible Server"
  value       = module.ibdaaprod_mysql-2.mysql_server_fqdn
}

output "mysql_server_version" {
  description = "The version of the MySQL server"
  value       = module.ibdaaprod_mysql-2.mysql_server_version
}

output "mysql_server_zone" {
  description = "The availability zone of the MySQL server"
  value       = module.ibdaaprod_mysql-2.mysql_server_zone
}

output "mysql_server_storage_config" {
  description = "The storage configuration of the MySQL server"
  value       = module.ibdaaprod_mysql-2.mysql_server_storage
}

