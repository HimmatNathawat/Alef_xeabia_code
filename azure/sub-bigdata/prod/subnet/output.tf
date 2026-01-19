# Workload Subnet Output
output "subnet_iaas_id" {
  description = "ID of the IaaS subnet"
  value       = module.subnet-iaas.subnet_id
}

# Databricks Private Subnet Output
output "subnet_databricks_private_id" {
  description = "ID of the Databricks Private subnet"
  value       = module.subnet-databricks-private.subnet_id
}

# Databricks Public Subnet Output
output "subnet_databricks_public_id" {
  description = "ID of the Databricks Public subnet"
  value       = module.subnet-databricks-public.subnet_id
}

# PostgreSQL Subnet Output
output "subnet_postgres_id" {
  description = "ID of the PostgreSQL subnet"
  value       = module.subnet-postgres.subnet_id
}