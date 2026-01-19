# VNet Peering Outputs
# vnet-ina peers with vnet-idn

# INA to IDN Peering Outputs
output "ina_to_idn_peering_id" {
  description = "INA to IDN peering ID"
  value       = module.peer_ina_to_idn.peerings["ina_to_idn"].id
}

output "ina_to_idn_peering_name" {
  description = "INA to IDN peering name"
  value       = module.peer_ina_to_idn.peerings["ina_to_idn"].name
}

# IDN to INA Peering Outputs
output "idn_to_ina_peering_id" {
  description = "IDN to INA peering ID"
  value       = module.peer_idn_to_ina.peerings["idn_to_ina"].id
}

output "idn_to_ina_peering_name" {
  description = "IDN to INA peering name"
  value       = module.peer_idn_to_ina.peerings["idn_to_ina"].name
}
