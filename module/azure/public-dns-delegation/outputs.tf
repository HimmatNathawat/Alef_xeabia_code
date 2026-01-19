output "ns_record_id" {
  description = "ID of the NS delegation record"
  value       = azurerm_dns_ns_record.delegation.id
}

output "ns_record_name" {
  description = "Name of the NS delegation record"
  value       = azurerm_dns_ns_record.delegation.name
}
