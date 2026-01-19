# Consolidated VNet Peering Outputs

# NPROD Hub-to-NPRD Spoke Peering Outputs
output "nprod_hub_to_nprd_spoke_peering_id" {
  description = "NPROD Hub to NPRD Spoke peering ID"
  value       = module.peer_nprod_to_nprd.nprod_hub_to_nprd_spoke_peering_id
}

output "nprod_hub_to_nprd_spoke_peering_name" {
  description = "NPROD Hub to NPRD Spoke peering name"
  value       = module.peer_nprod_to_nprd.nprod_hub_to_nprd_spoke_peering_name
}

# NPRD Spoke-to-NPROD Hub Peering Outputs
output "nprd_spoke_to_nprod_hub_peering_id" {
  description = "NPRD Spoke to NPROD Hub peering ID"
  value       = module.peer_nprd_to_nprod.nprd_spoke_to_nprod_hub_peering_id
}

output "nprd_spoke_to_nprod_hub_peering_name" {
  description = "NPRD Spoke to NPROD Hub peering name"
  value       = module.peer_nprd_to_nprod.nprd_spoke_to_nprod_hub_peering_name
}

# Combined Status
output "peering_status" {
  description = "Combined peering status"
  value = {
    nprod_hub_to_nprd_spoke = {
      id     = module.peer_nprod_to_nprd.nprod_hub_to_nprd_spoke_peering_id
      name   = module.peer_nprod_to_nprd.nprod_hub_to_nprd_spoke_peering_name
      status = "Connected"
    }
    nprd_spoke_to_nprod_hub = {
      id     = module.peer_nprd_to_nprod.nprd_spoke_to_nprod_hub_peering_id
      name   = module.peer_nprd_to_nprod.nprd_spoke_to_nprod_hub_peering_name
      status = "Connected"
    }
  }
}

# All Peerings Map
output "all_peerings" {
  description = "All VNet peerings"
  value = {
    nprod_hub_to_nprd_spoke = module.peer_nprod_to_nprd.peerings
    nprd_spoke_to_nprod_hub = module.peer_nprd_to_nprod.peerings
  }
}
