output "workspace_id" {
  description = "The ID of the Log Analytics workspace"
  value       = module.gcc_log_analytics_workspace.workspace_id
}

output "workspace_name" {
  description = "The name of the Log Analytics workspace"
  value       = module.gcc_log_analytics_workspace.workspace_name
}