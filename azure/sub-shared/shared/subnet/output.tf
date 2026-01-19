output "iaas_subnet_id" {
  description = "The ID of the IAAS subnet"
  value       = module.subnet-iaas.subnet_id
}

output "iaas_subnet_name" {
  description = "The name of the IAAS subnet"
  value       = module.subnet-iaas.subnet_name
}

output "aks_subnet_id" {
  description = "The ID of the AKS subnet"
  value       = module.subnet_aks.subnet_id
}

output "aks_subnet_name" {
  description = "The name of the AKS subnet"
  value       = module.subnet_aks.subnet_name
}

output "loadbalancer_subnet_id" {
  description = "The ID of the Load Balancer subnet"
  value       = module.subnet_lb.subnet_id
}

output "loadbalancer_subnet_name" {
  description = "The name of the Load Balancer subnet"
  value       = module.subnet_lb.subnet_name
}

output "db_subnet_id" {
  description = "The ID of the DB subnet"
  value       = module.subnet_db.subnet_id
}

output "db_subnet_name" {
  description = "The name of the DB subnet"
  value       = module.subnet_db.subnet_name
}