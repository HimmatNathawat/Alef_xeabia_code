# Log Analytics Workspace Outputs

output "workspace_id" {
  description = "The ID of the Log Analytics workspace"
  value       = module.ibdaa_nprd_log_analytics.workspace_id
}

output "workspace_name" {
  description = "The name of the Log Analytics workspace"
  value       = module.ibdaa_nprd_log_analytics.workspace_id
}
