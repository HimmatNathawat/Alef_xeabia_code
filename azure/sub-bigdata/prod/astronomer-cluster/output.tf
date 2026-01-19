# ----------------------------
# Outputs
# ----------------------------

output "astro_prod_deployment_id" {
  description = "The unique ID of the Production deployment in Astronomer."
  value       = module.astro_prod.deployment_id
}

output "astro_prod_airflow_version" {
  description = "The Apache Airflow version running in the Production deployment."
  value       = module.astro_prod.airflow_version
}
