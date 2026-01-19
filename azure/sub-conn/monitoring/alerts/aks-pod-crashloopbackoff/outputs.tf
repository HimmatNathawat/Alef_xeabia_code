output "alert_id" {
  description = "ID of the CrashLoopBackOff alert"
  value       = module.aks_pod_crashloop_alert.alert_id
}

output "alert_name" {
  description = "Name of the CrashLoopBackOff alert"
  value       = module.aks_pod_crashloop_alert.alert_name
}
