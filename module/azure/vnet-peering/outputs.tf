# VNet Peering Module Outputs

# Output all peerings as a map
output "peerings" {
  description = "Map of all VNet peerings"
  value = {
    for key, peering in azurerm_virtual_network_peering.peerings : key => {
      id     = peering.id
      name   = peering.name
      status = "Initiated"
    }
  }
}

# Individual outputs for backward compatibility
output "hub_to_spoke_peering_id" {
  description = "Hub to Spoke peering ID"
  value       = try(azurerm_virtual_network_peering.peerings["hub_to_spoke"].id, null)
}

output "spoke_to_hub_peering_id" {
  description = "Spoke to Hub peering ID"
  value       = try(azurerm_virtual_network_peering.peerings["spoke_to_hub"].id, null)
}

output "hub_to_spoke_peering_name" {
  description = "Hub to Spoke peering name"
  value       = try(azurerm_virtual_network_peering.peerings["hub_to_spoke"].name, null)
}

output "spoke_to_hub_peering_name" {
  description = "Spoke to Hub peering name"
  value       = try(azurerm_virtual_network_peering.peerings["spoke_to_hub"].name, null)
}

# NPROD Hub-to-NPRD Spoke specific outputs
output "nprod_hub_to_nprd_spoke_peering_id" {
  description = "NPROD Hub to NPRD Spoke peering ID"
  value       = try(azurerm_virtual_network_peering.peerings["nprod_hub_to_nprd_spoke"].id, null)
}

output "nprod_hub_to_nprd_spoke_peering_name" {
  description = "NPROD Hub to NPRD Spoke peering name"
  value       = try(azurerm_virtual_network_peering.peerings["nprod_hub_to_nprd_spoke"].name, null)
}

# NPRD Spoke-to-NPROD Hub specific outputs
output "nprd_spoke_to_nprod_hub_peering_id" {
  description = "NPRD Spoke to NPROD Hub peering ID"
  value       = try(azurerm_virtual_network_peering.peerings["nprd_spoke_to_nprod_hub"].id, null)
}

output "nprd_spoke_to_nprod_hub_peering_name" {
  description = "NPRD Spoke to NPROD Hub peering name"
  value       = try(azurerm_virtual_network_peering.peerings["nprd_spoke_to_nprod_hub"].name, null)
}

output "peering_status" {
  description = "Peering status information"
  value = {
    for key, peering in azurerm_virtual_network_peering.peerings : key => {
      id     = peering.id
      name   = peering.name
      status = "Initiated"
    }
  }
}
