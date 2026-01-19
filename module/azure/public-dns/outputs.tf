output "dns_zone_id" {
  description = "The DNS Zone ID"
  value       = azurerm_dns_zone.this.id
}

output "dns_zone_name" {
  description = "The DNS Zone name"
  value       = azurerm_dns_zone.this.name
}

output "name_servers" {
  description = "A list of values that make up the NS record for the zone"
  value       = azurerm_dns_zone.this.name_servers
}

output "max_number_of_record_sets" {
  description = "Maximum number of record sets that can be created in this DNS zone"
  value       = azurerm_dns_zone.this.max_number_of_record_sets
}

output "number_of_record_sets" {
  description = "The number of record sets currently in the DNS zone"
  value       = azurerm_dns_zone.this.number_of_record_sets
}

output "a_record_fqdns" {
  description = "Map of A record names to their FQDNs"
  value       = { for k, v in azurerm_dns_a_record.this : k => v.fqdn }
}

output "aaaa_record_fqdns" {
  description = "Map of AAAA record names to their FQDNs"
  value       = { for k, v in azurerm_dns_aaaa_record.this : k => v.fqdn }
}

output "cname_record_fqdns" {
  description = "Map of CNAME record names to their FQDNs"
  value       = { for k, v in azurerm_dns_cname_record.this : k => v.fqdn }
}

output "mx_record_fqdns" {
  description = "Map of MX record names to their FQDNs"
  value       = { for k, v in azurerm_dns_mx_record.this : k => v.fqdn }
}

output "txt_record_fqdns" {
  description = "Map of TXT record names to their FQDNs"
  value       = { for k, v in azurerm_dns_txt_record.this : k => v.fqdn }
}
