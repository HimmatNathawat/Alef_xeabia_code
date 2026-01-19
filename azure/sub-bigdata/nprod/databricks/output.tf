
# --------------------------
# Outputs
# --------------------------
output "databricks_workspace_id" {
  description = "Databricks workspace ID"
  value       = module.databricks.workspace_id
}

output "databricks_workspace_name" {
  description = "Databricks workspace Name"
  value       = module.databricks.workspace_name
}

output "databricks_workspace_url" {
  description = "Databricks workspace URL"
  value       = module.databricks.workspace_url
}

output "databricks_managed_rg" {
  description = "Databricks Managed Resource Group"
  value       = module.databricks.workspace_managed_rg
}

output "databricks_diag_id" {
  description = "Databricks Diagnostic Setting ID"
  value       = module.databricks.diagnostic_setting_id
}
