# Workload Subnet Outputs
output "subnet_iaas_id" {
  description = "ID of the IAAS subnet"
  value       = module.subnet-iaas.subnet_id
}

output "subnet_iaas_name" {
  description = "Name of the IAAS subnet"
  value       = module.subnet-iaas.subnet_name
}

# AKS Subnet Outputs
output "subnet_aks_id" {
  description = "ID of the AKS subnet"
  value       = module.subnet-aks.subnet_id
}

output "subnet_aks_name" {
  description = "Name of the AKS subnet"
  value       = module.subnet-aks.subnet_name
}

# Load Balancer Subnet Outputs
output "subnet_lb_id" {
  description = "ID of the Load Balancer subnet"
  value       = module.subnet-lb.subnet_id
}

output "subnet_lb_name" {
  description = "Name of the Load Balancer subnet"
  value       = module.subnet-lb.subnet_name
}

# MySQL DB Subnet Outputs
output "subnet_mysql_id" {
  description = "ID of the MySQL DB subnet"
  value       = module.subnet-mysql.subnet_id
}

output "subnet_mysql_name" {
  description = "Name of the MySQL DB subnet"
  value       = module.subnet-mysql.subnet_name
}

# PostgreSQL DB Subnet Outputs
output "subnet_postgres_id" {
  description = "ID of the PostgreSQL DB subnet"
  value       = module.subnet-postgres.subnet_id
}

output "subnet_postgres_name" {
  description = "Name of the PostgreSQL DB subnet"
  value       = module.subnet-postgres.subnet_name
}

# Function App Subnet Outputs
output "subnet_fapp_id" {
  description = "ID of the Function App subnet"
  value       = module.subnet-fapp.subnet_id
}

output "subnet_fapp_name" {
  description = "Name of the Function App subnet"
  value       = module.subnet-fapp.subnet_name
}