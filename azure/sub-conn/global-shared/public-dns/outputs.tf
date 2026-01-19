# Public DNS - Outputs
output "parent_dns_zone" {
  description = "Parent DNS zone information"
  value = {
    name         = module.parent_dns_zone.dns_zone_name
    name_servers = module.parent_dns_zone.name_servers
    id           = module.parent_dns_zone.dns_zone_id
  }
}

output "child_dns_zone" {
  description = "Child DNS zone information"
  value = {
    name         = module.child_dns_zone.dns_zone_name
    name_servers = module.child_dns_zone.name_servers
    id           = module.child_dns_zone.dns_zone_id
  }
}

output "dns_zones" {
  description = "All DNS zones"
  value = {
    parent = module.parent_dns_zone.dns_zone_name
    child  = module.child_dns_zone.dns_zone_name
  }
}
