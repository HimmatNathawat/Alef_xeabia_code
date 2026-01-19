output "resource_group_name" {
  description = "Name of the created resource group"
  value       = module.itops_conn_prod_rg.resource_group_name
}

output "resource_group_id" {
  description = "ID of the created resource group"
  value       = module.itops_conn_prod_rg.resource_group_id
}

output "resource_group_location" {
  description = "Location of the created resource group"
  value       = module.itops_conn_prod_rg.resource_group_location
}
