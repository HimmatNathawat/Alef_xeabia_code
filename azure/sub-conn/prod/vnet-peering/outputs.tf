# ===========================
# PROD → GCC Peering Outputs
# ===========================
output "prod_hub_to_gcc_peering_id" {
  value = module.peer_prod_to_gcc.hub_to_spoke_peering_id
}

output "prod_hub_to_gcc_peering_name" {
  value = module.peer_prod_to_gcc.hub_to_spoke_peering_name
}

output "gcc_to_prod_hub_peering_id" {
  value = module.peer_gcc_to_prod.spoke_to_hub_peering_id
}

output "gcc_to_prod_hub_peering_name" {
  value = module.peer_gcc_to_prod.spoke_to_hub_peering_name
}

# ===========================
# PROD → IBDAA Peering Outputs
# ===========================
output "prod_hub_to_ibdaa_peering_id" {
  value = module.peer_prod_to_ibdaa.hub_to_spoke_peering_id
}

output "prod_hub_to_ibdaa_peering_name" {
  value = module.peer_prod_to_ibdaa.hub_to_spoke_peering_name
}

output "ibdaa_to_prod_hub_peering_id" {
  value = module.peer_ibdaa_to_prod.spoke_to_hub_peering_id
}

output "ibdaa_to_prod_hub_peering_name" {
  value = module.peer_ibdaa_to_prod.spoke_to_hub_peering_name
}

# ===========================
# PROD → ONLP Peering Outputs
# ===========================
output "prod_hub_to_onlp_peering_id" {
  value = module.peer_prod_to_onlp.hub_to_spoke_peering_id
}

output "prod_hub_to_onlp_peering_name" {
  value = module.peer_prod_to_onlp.hub_to_spoke_peering_name
}

output "onlp_to_prod_hub_peering_id" {
  value = module.peer_onlp_to_prod.spoke_to_hub_peering_id
}

output "onlp_to_prod_hub_peering_name" {
  value = module.peer_onlp_to_prod.spoke_to_hub_peering_name
}

# ===========================
# Combined Peering Status
# ===========================
output "prod_peering_status" {
  value = merge(
    module.peer_prod_to_gcc.peering_status,
    module.peer_gcc_to_prod.peering_status,
    module.peer_prod_to_ibdaa.peering_status,
    module.peer_ibdaa_to_prod.peering_status,
    module.peer_prod_to_onlp.peering_status,
    module.peer_onlp_to_prod.peering_status
  )
}
