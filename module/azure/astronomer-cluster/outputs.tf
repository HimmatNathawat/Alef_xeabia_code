# ============================================================
# Outputs
# ============================================================

# Workspace output (handles both new and existing)
output "workspace_id" {
  description = "The ID of the Astronomer workspace (existing or newly created)."
  value = (
    length(astro_workspace.astro_workspace) > 0 ?
    astro_workspace.astro_workspace[0].id :
    var.existing_workspace_id
  )
}

# Deployment outputs
output "deployment_id" {
  description = "The ID of the Astronomer deployment."
  value       = length(astro_deployment.astro_deployment) > 0 ? astro_deployment.astro_deployment[0].id : null
}

output "deployment_name" {
  description = "The name of the Astronomer deployment."
  value       = length(astro_deployment.astro_deployment) > 0 ? astro_deployment.astro_deployment[0].name : null
}

output "airflow_version" {
  description = "The Apache Airflow version used in this deployment."
  value       = length(astro_deployment.astro_deployment) > 0 ? astro_deployment.astro_deployment[0].airflow_version : null
}

output "cluster_id" {
  description = "The ID of the Astronomer cluster (if created)."
  value       = length(astro_cluster.astro_cluster) > 0 ? astro_cluster.astro_cluster[0].id : null
}
