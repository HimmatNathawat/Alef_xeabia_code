output "api_slow_response_alert_id" {
  description = "The ID of the API Slow Response Scheduled Query Alert"
  value       = module.api_slow_response_alert.alert_id
}

output "api_slow_response_alert_name" {
  description = "The name of the API Slow Response Scheduled Query Alert"
  value       = module.api_slow_response_alert.alert_name
}