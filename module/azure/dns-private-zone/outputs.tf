# DNS Module Outputs - Dynamic Approach

# Main output - all zones as a map
output "dns_zones" {
  description = "Map of all private DNS zones with their IDs and names"
  value = {
    for key, zone in azurerm_private_dns_zone.dns_zones : key => {
      id   = zone.id
      name = zone.name
    }
  }
}

# Individual zone accessors for easy reference
output "zone_ids" {
  description = "Map of zone IDs by service name"
  value = {
    for key, zone in azurerm_private_dns_zone.dns_zones : key => zone.id
  }
}

output "zone_names" {
  description = "Map of zone names by service name"
  value = {
    for key, zone in azurerm_private_dns_zone.dns_zones : key => zone.name
  }
}

# DNS zone VNet links
output "dns_links" {
  description = "Map of all private DNS zone VNet links"
  value = {
    for key, link in azurerm_private_dns_zone_virtual_network_link.dns_links : key => {
      id   = link.id
      name = link.name
    }
  }
}

# Backward compatibility outputs (deprecated - use dns_zones instead)
output "storage_dns_zone_id" {
  description = "ID of the blob storage private DNS zone (deprecated - use dns_zones[\"blob\"].id)"
  value       = try(azurerm_private_dns_zone.dns_zones["blob"].id, null)
}

output "file_dns_zone_id" {
  description = "ID of the file storage private DNS zone (deprecated - use dns_zones[\"file\"].id)"
  value       = try(azurerm_private_dns_zone.dns_zones["file"].id, null)
}

output "storage_dns_zone_name" {
  description = "Name of the blob storage private DNS zone (deprecated - use dns_zones[\"blob\"].name)"
  value       = try(azurerm_private_dns_zone.dns_zones["blob"].name, null)
}

output "file_dns_zone_name" {
  description = "Name of the file storage private DNS zone (deprecated - use dns_zones[\"file\"].name)"
  value       = try(azurerm_private_dns_zone.dns_zones["file"].name, null)
}

# MySQL and PostgreSQL outputs
output "mysql_dns_zone_id" {
  description = "ID of the MySQL private DNS zone (deprecated - use dns_zones[\"mysql\"].id)"
  value       = try(azurerm_private_dns_zone.dns_zones["mysql"].id, null)
}

output "mysql_dns_zone_name" {
  description = "Name of the MySQL private DNS zone (deprecated - use dns_zones[\"mysql\"].name)"
  value       = try(azurerm_private_dns_zone.dns_zones["mysql"].name, null)
}

output "postgres_dns_zone_id" {
  description = "ID of the PostgreSQL private DNS zone (deprecated - use dns_zones[\"postgres\"].id)"
  value       = try(azurerm_private_dns_zone.dns_zones["postgres"].id, null)
}

output "postgres_dns_zone_name" {
  description = "Name of the PostgreSQL private DNS zone (deprecated - use dns_zones[\"postgres\"].name)"
  value       = try(azurerm_private_dns_zone.dns_zones["postgres"].name, null)
}

# Key Vault outputs
output "keyvault_dns_zone_id" {
  description = "ID of the Key Vault private DNS zone (deprecated - use dns_zones[\"keyvault\"].id)"
  value       = try(azurerm_private_dns_zone.dns_zones["keyvault"].id, null)
}

output "keyvault_dns_zone_name" {
  description = "Name of the Key Vault private DNS zone (deprecated - use dns_zones[\"keyvault\"].name)"
  value       = try(azurerm_private_dns_zone.dns_zones["keyvault"].name, null)
}
