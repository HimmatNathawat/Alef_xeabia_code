# Cross-Subscription DNS Outputs

# Hub (Non-Prod) DNS Zone Outputs - Dynamic Approach
output "hub_dns_zones" {
  description = "Hub Private DNS Zones (all services)"
  value       = module.dns_nprod.dns_zones
}

# Individual Hub zone accessors for backward compatibility
output "hub_storage_dns_zone_id" {
  description = "Hub Storage Private DNS Zone ID (deprecated - use hub_dns_zones[\"blob\"].id)"
  value       = try(module.dns_nprod.dns_zones["blob"].id, null)
}

output "hub_file_dns_zone_id" {
  description = "Hub File Private DNS Zone ID (deprecated - use hub_dns_zones[\"file\"].id)"
  value       = try(module.dns_nprod.dns_zones["file"].id, null)
}

output "hub_mysql_dns_zone_id" {
  description = "Hub MySQL Private DNS Zone ID (deprecated - use hub_dns_zones[\"mysql\"].id)"
  value       = try(module.dns_nprod.dns_zones["mysql"].id, null)
}

output "hub_keyvault_dns_zone_id" {
  description = "Hub Key Vault Private DNS Zone ID (deprecated - use hub_dns_zones[\"keyvault\"].id)"
  value       = try(module.dns_nprod.dns_zones["keyvault"].id, null)
}

output "hub_acr_dns_zone_id" {
  description = "Hub ACR Private DNS Zone ID (deprecated - use hub_dns_zones[\"acr\"].id)"
  value       = try(module.dns_nprod.dns_zones["acr"].id, null)
}

# Spoke (NPRD) DNS Zone Outputs - Referenced from Hub (Dynamic)
output "spoke_dns_zones" {
  description = "Spoke Private DNS Zones (referenced from Hub)"
  value       = module.dns_nprod.dns_zones
}

# Individual Spoke zone accessors for backward compatibility
output "spoke_storage_dns_zone_id" {
  description = "Spoke Storage Private DNS Zone ID (referenced from Hub)"
  value       = module.dns_nprod.dns_zones["blob"].id
}

output "spoke_file_dns_zone_id" {
  description = "Spoke File Private DNS Zone ID (referenced from Hub)"
  value       = module.dns_nprod.dns_zones["file"].id
}

output "spoke_mysql_dns_zone_id" {
  description = "Spoke MySQL Private DNS Zone ID (referenced from Hub)"
  value       = module.dns_nprod.dns_zones["mysql"].id
}

output "spoke_postgres_dns_zone_id" {
  description = "Spoke PostgreSQL Private DNS Zone ID (referenced from Hub)"
  value       = module.dns_nprod.dns_zones["postgres"].id
}

output "spoke_keyvault_dns_zone_id" {
  description = "Spoke Key Vault Private DNS Zone ID (referenced from Hub)"
  value       = module.dns_nprod.dns_zones["keyvault"].id
}

output "spoke_acr_dns_zone_id" {
  description = "Spoke ACR Private DNS Zone ID (referenced from Hub)"
  value       = module.dns_nprod.dns_zones["acr"].id
}

# Combined DNS Zone Information - Dynamic Approach
output "dns_zone_info" {
  description = "Complete DNS zone information for both Hub and Spoke (dynamic)"
  value = {
    hub   = module.dns_nprod.dns_zones
    spoke = module.dns_nprod.dns_zones
  }
}

# Legacy combined output for backward compatibility
output "dns_zone_info_legacy" {
  description = "Legacy DNS zone information format (deprecated - use dns_zone_info)"
  value = {
    hub = {
      storage_zone = {
        id   = try(module.dns_nprod.dns_zones["blob"].id, null)
        name = try(module.dns_nprod.dns_zones["blob"].name, null)
      }
      file_zone = {
        id   = try(module.dns_nprod.dns_zones["file"].id, null)
        name = try(module.dns_nprod.dns_zones["file"].name, null)
      }
      mysql_zone = {
        id   = try(module.dns_nprod.dns_zones["mysql"].id, null)
        name = try(module.dns_nprod.dns_zones["mysql"].name, null)
      }
      keyvault_zone = {
        id   = try(module.dns_nprod.dns_zones["keyvault"].id, null)
        name = try(module.dns_nprod.dns_zones["keyvault"].name, null)
      }
      acr_zone = {
        id   = try(module.dns_nprod.dns_zones["acr"].id, null)
        name = try(module.dns_nprod.dns_zones["acr"].name, null)
      }
    }
    spoke = {
      storage_zone = {
        id   = module.dns_nprod.dns_zones["blob"].id
        name = module.dns_nprod.dns_zones["blob"].name
      }
      file_zone = {
        id   = module.dns_nprod.dns_zones["file"].id
        name = module.dns_nprod.dns_zones["file"].name
      }
      mysql_zone = {
        id   = module.dns_nprod.dns_zones["mysql"].id
        name = module.dns_nprod.dns_zones["mysql"].name
      }
      keyvault_zone = {
        id   = module.dns_nprod.dns_zones["keyvault"].id
        name = module.dns_nprod.dns_zones["keyvault"].name
      }
      acr_zone = {
        id   = module.dns_nprod.dns_zones["acr"].id
        name = module.dns_nprod.dns_zones["acr"].name
      }
    }
  }
}
