# Private Endpoint Module Outputs

# Output all private endpoints as a map
output "endpoints" {
  description = "Map of all private endpoints"
  value = {
    for key, endpoint in azurerm_private_endpoint.endpoints : key => {
      id   = endpoint.id
      name = endpoint.name
      fqdn = try(endpoint.private_dns_zone_configs[0].record_sets[0].fqdn, null)
    }
  }
}

# Individual outputs for backward compatibility
output "blob_private_endpoint_id" {
  description = "ID of the blob private endpoint"
  value       = try(azurerm_private_endpoint.endpoints["blob"].id, null)
}

output "file_private_endpoint_id" {
  description = "ID of the file private endpoint"
  value       = try(azurerm_private_endpoint.endpoints["file"].id, null)
}

output "blob_private_endpoint_fqdn" {
  description = "FQDN of the blob private endpoint"
  value       = try(azurerm_private_endpoint.endpoints["blob"].private_dns_zone_configs[0].record_sets[0].fqdn, null)
}

output "file_private_endpoint_fqdn" {
  description = "FQDN of the file private endpoint"
  value       = try(azurerm_private_endpoint.endpoints["file"].private_dns_zone_configs[0].record_sets[0].fqdn, null)
}
