# Outputs from EventHub module
output "eventhub_namespace_id" {
  value       = module.eventhub.eventhub_namespace_id
  description = "Event Hub Namespace ID"
}

output "eventhub_name" {
  value       = module.eventhub.eventhub_name
  description = "Event Hub Name"
}

output "eventhub_id" {
  value       = module.eventhub.eventhub_id
  description = "Event Hub ID"
}

# Outputs from Private Endpoint module
output "private_endpoints" {
  value       = module.pe-alef-assignments-ibdaa_prod-transfer-poc.endpoints
  description = "Map of private endpoints with ID, name, and FQDN"
}

# Optional – if you want just one endpoint ID (for example EventHub one)
output "eventhub_private_endpoint_id" {
  value       = try(module.pe-alef-assignments-ibdaa_prod-transfer-poc.endpoints["eventhub-pe"].id, null)
  description = "Private Endpoint ID for EventHub"
}

output "eventhub_private_endpoint_fqdn" {
  value       = try(module.pe-alef-assignments-ibdaa_prod-transfer-poc.endpoints["eventhub-pe"].fqdn, null)
  description = "Private Endpoint FQDN for EventHub"
}
