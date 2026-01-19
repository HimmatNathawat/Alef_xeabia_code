output "alert_id" {
  description = "ID of the WAF block spike alert"
  value       = module.waf_block_spike_alert.alert_id
}

output "alert_name" {
  description = "Name of the WAF block spike alert"
  value       = module.waf_block_spike_alert.alert_name
}
