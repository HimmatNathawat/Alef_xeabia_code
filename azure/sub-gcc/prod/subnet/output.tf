# ------------------------------
# Subnet Outputs
# ------------------------------

## Workload Subnet
output "subnet_iaas_name" {
  description = "The name of the workload subnet"
  value       = module.subnet_iaas.subnet_name
}

output "subnet_iaas_id" {
  description = "The ID of the workload subnet"
  value       = module.subnet_iaas.subnet_id
}

## AKS Subnet
output "subnet_aks_name" {
  description = "The name of the AKS subnet"
  value       = module.subnet_aks.subnet_name
}

output "subnet_aks_id" {
  description = "The ID of the AKS subnet"
  value       = module.subnet_aks.subnet_id
}

## Application Gateway Subnet
output "subnet_lb_name" {
  description = "The name of the application gateway subnet"
  value       = module.subnet_lb.subnet_name
}

output "subnet_lb_id" {
  description = "The ID of the application gateway subnet"
  value       = module.subnet_lb.subnet_id
}

## MySQL DB Subnet
output "subnet_mysql_name" {
  description = "The name of the MySQL DB subnet"
  value       = module.subnet_mysql.subnet_name
}

output "subnet_mysql_id" {
  description = "The ID of the MySQL DB subnet"
  value       = module.subnet_mysql.subnet_id
}

## PostgreSQL DB Subnet
output "subnet_postgres_name" {
  description = "The name of the PostgreSQL DB subnet"
  value       = module.subnet_postgres.subnet_name
}

output "subnet_postgres_id" {
  description = "The ID of the PostgreSQL DB subnet"
  value       = module.subnet_postgres.subnet_id
}

## Function App Subnet
output "subnet_fapp_name" {
  description = "The name of the function app subnet"
  value       = module.subnet_fapp.subnet_name
}

output "subnet_fapp_id" {
  description = "The ID of the function app subnet"
  value       = module.subnet_fapp.subnet_id
}
