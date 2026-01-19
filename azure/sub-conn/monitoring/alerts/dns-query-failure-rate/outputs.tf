output "dns_query_failure_alert_id" {
  description = "The ID of the DNS Query Failure Rate Alert"
  value       = module.dns_query_failure_alert.dns_failure_alert_id
}

output "dns_query_failure_alert_name" {
  description = "The name of the DNS Query Failure Rate Alert"
  value       = module.dns_query_failure_alert.dns_failure_alert_name
}

output "dns_query_failure_alert_description" {
  description = "Description of the DNS Query Failure Rate Alert"
  value       = module.dns_query_failure_alert.dns_failure_alert_description
}

output "dns_query_failure_alert_scope" {
  description = "Scope (Log Analytics workspace) for this alert"
  value       = module.dns_query_failure_alert.dns_failure_alert_scope
}
