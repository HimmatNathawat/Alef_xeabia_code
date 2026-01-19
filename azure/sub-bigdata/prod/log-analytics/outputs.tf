# Log Analytics Workspace Outputs

output "workspace_id" {
  description = "The ID of the Log Analytics workspace"
  value       = module.law_bg_prod.workspace_id
}

output "workspace_name" {
  description = "The name of the Log Analytics workspace"
  value       = module.law_bg_prod.workspace_name
}
