# --------------------------------------
# Subnet Outputs for MOE Infrastructure
# --------------------------------------

# ---------------- IaaS Subnet ----------------
output "subnet_iaas_id" {
  description = "ID of the IaaS subnet"
  value       = module.subnet-iaas.subnet_id
}

output "subnet_iaas_name" {
  description = "Name of the IaaS subnet"
  value       = module.subnet-iaas.subnet_name
}

# ---------------- AKS Subnet ----------------
output "subnet_aks_id" {
  description = "ID of the AKS subnet"
  value       = module.subnet-aks.subnet_id
}

output "subnet_aks_name" {
  description = "Name of the AKS subnet"
  value       = module.subnet-aks.subnet_name
}

# ---------------- Load Balancer Subnet ----------------
output "subnet_lb_id" {
  description = "ID of the Load Balancer (App Gateway) subnet"
  value       = module.subnet-lb.subnet_id
}

output "subnet_lb_name" {
  description = "Name of the Load Balancer (App Gateway) subnet"
  value       = module.subnet-lb.subnet_name
}

# ---------------- MySQL Subnet ----------------
output "subnet_mysql_id" {
  description = "ID of the MySQL Flexible Server subnet"
  value       = module.subnet-mysql.subnet_id
}

output "subnet_mysql_name" {
  description = "Name of the MySQL subnet"
  value       = module.subnet-mysql.subnet_name
}

# ---------------- PostgreSQL Subnet ----------------
output "subnet_postgres_id" {
  description = "ID of the PostgreSQL Flexible Server subnet"
  value       = module.subnet-postgres.subnet_id
}

output "subnet_postgres_name" {
  description = "Name of the PostgreSQL subnet"
  value       = module.subnet-postgres.subnet_name
}

# ---------------- Function App Subnet ----------------
output "subnet_fapp_id" {
  description = "ID of the Function App subnet"
  value       = module.subnet-fapp.subnet_id
}

output "subnet_fapp_name" {
  description = "Name of the Function App subnet"
  value       = module.subnet-fapp.subnet_name
}

# ------------------------------------------------------------
# Combined Output Map (Cleaned)
# ------------------------------------------------------------
output "moe_subnets" {
  description = "Map of all MOE subnet IDs and names"
  value = {
    iaas = {
      id   = module.subnet-iaas.subnet_id
      name = module.subnet-iaas.subnet_name
    }
    aks = {
      id   = module.subnet-aks.subnet_id
      name = module.subnet-aks.subnet_name
    }
    lb = {
      id   = module.subnet-lb.subnet_id
      name = module.subnet-lb.subnet_name
    }
    mysql = {
      id   = module.subnet-mysql.subnet_id
      name = module.subnet-mysql.subnet_name
    }
    postgres = {
      id   = module.subnet-postgres.subnet_id
      name = module.subnet-postgres.subnet_name
    }
    fapp = {
      id   = module.subnet-fapp.subnet_id
      name = module.subnet-fapp.subnet_name
    }
  }
}