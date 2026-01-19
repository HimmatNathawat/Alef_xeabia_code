# DNS Module
# Creates Private DNS Zones for storage account private endpoints

# Single resource block to create multiple Private DNS Zones
resource "azurerm_private_dns_zone" "dns_zones" {
  for_each            = var.dns_zones
  name                = each.value.zone_name
  resource_group_name = var.resource_group_name
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Unified VNet links for DNS zones
resource "azurerm_private_dns_zone_virtual_network_link" "dns_links" {
  for_each = merge(
    # Handle single VNet scenario (backward compatibility)
    var.vnet_id != null ? {
      for zone_key, zone in var.dns_zones : "${zone_key}-single" => {
        zone_key = zone_key
        vnet_key = "single"
        zone = zone
        vnet = {
          vnet_id = var.vnet_id
          link_name = zone.link_name
          registration_enabled = false
        }
      }
    } : {},
    # Handle multiple VNets scenario
    {
      for combo in flatten([
        for zone_key, zone in var.dns_zones : [
          for vnet_key, vnet in var.vnet_links : {
            key = "${zone_key}-${vnet_key}"
            zone_key = zone_key
            vnet_key = vnet_key
            zone = zone
            vnet = vnet
          }
        ]
      ]) : combo.key => combo
    }
  )
  
  name                  = var.vnet_id != null && each.value.vnet_key == "single" ? each.value.zone.link_name : "${each.value.zone.link_name}-${each.value.vnet_key}"
  resource_group_name   = var.vnet_link_resource_group_name != "" ? var.vnet_link_resource_group_name : var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.dns_zones[each.value.zone_key].name
  virtual_network_id    = each.value.vnet.vnet_id
  registration_enabled  = each.value.vnet.registration_enabled
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = false
    ignore_changes  = [tags["Created"], registration_enabled ]
  }
}
