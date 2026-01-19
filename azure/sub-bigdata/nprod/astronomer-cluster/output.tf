# ----------------------------
# Outputs
# ----------------------------

output "astro_dev_deployment_id" {
  description = "The unique ID of the development deployment in Astronomer."
  value       = module.astro_dev.deployment_id
}

output "astro_preprod_deployment_id" {
  description = "The unique ID of the pre-production deployment in Astronomer."
  value       = module.astro_preprod.deployment_id
}

output "astro_dev_airflow_version" {
  description = "The Apache Airflow version running in the development deployment."
  value       = module.astro_dev.airflow_version
}

output "astro_preprod_airflow_version" {
  description = "The Apache Airflow version running in the pre-production deployment."
  value       = module.astro_preprod.airflow_version
}
