

# Output - Service Bus Namespace Resource ID
output "servicebus_namespace_id" {
  description = "Service Bus Namespace Resource ID"
  value       = module.servicebus.namespace_id
}

#  Output - Service Bus Namespace Name
output "servicebus_namespace_name" {
  description = "Service Bus Namespace Name"
  value       = module.servicebus.namespace_name
}

# Output - Private Endpoint Resource IDs (from Private Endpoint Module)
output "servicebus_private_endpoint_id" {
  description = "Resource IDs of Private Endpoints created for Service Bus Namespace"
  value       = module.pe-servicebus-alef-ibdaa-prod-ns.endpoints
}
