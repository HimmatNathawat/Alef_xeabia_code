output "prometheus_workspace_id" {
  description = "The ID of the Azure Monitor workspace for Prometheus"
  value       = module.monitor.id
}

output "prometheus_workspace_name" {
  description = "The name of the Azure Monitor workspace for Prometheus"
  value       = module.monitor.name
}

output "data_collection_endpoint_id" {
  description = "The ID of the data collection endpoint"
  value       = module.monitor.data_collection_endpoint_ids["prom"]
}
