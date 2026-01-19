# -----------------------------
# Optional: Output App Service Alert Details
# -----------------------------
output "appservice_alert_id" {
  description = "The ID of the App Service Down Log Analytics Alert"
  value       = module.appservice_down_log_alert.appservice_alert_id
}

output "appservice_alert_name" {
  description = "The name of the App Service Down Log Analytics Alert"
  value       = module.appservice_down_log_alert.appservice_alert_name
}

output "appservice_alert_description" {
  description = "Description of the App Service Down Log Analytics Alert"
  value       = module.appservice_down_log_alert.appservice_alert_description
}

output "appservice_alert_scope" {
  description = "The scope (Log Analytics workspace) for this alert"
  value       = module.appservice_down_log_alert.appservice_alert_scope
}
