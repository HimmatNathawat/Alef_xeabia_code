# VNet Peering Outputs - Production
# vnet-conn-itops-prod peers with vnet-itops-prod and vnet-cx-prod

# Conn-ITOPS-PROD to ITOPS-PROD Peering Outputs
output "conn_itops_prod_to_itops_prod_peering_id" {
  description = "Conn-ITOPS-PROD to ITOPS-PROD peering ID"
  value       = module.peer_conn_itops_prod_to_itops_prod.peerings["conn_itops_prod_to_itops_prod"].id
}

output "conn_itops_prod_to_itops_prod_peering_name" {
  description = "Conn-ITOPS-PROD to ITOPS-PROD peering name"
  value       = module.peer_conn_itops_prod_to_itops_prod.peerings["conn_itops_prod_to_itops_prod"].name
}

# ITOPS-PROD to Conn-ITOPS-PROD Peering Outputs
output "itops_prod_to_conn_itops_prod_peering_id" {
  description = "ITOPS-PROD to Conn-ITOPS-PROD peering ID"
  value       = module.peer_itops_prod_to_conn_itops_prod.peerings["itops_prod_to_conn_itops_prod"].id
}

output "itops_prod_to_conn_itops_prod_peering_name" {
  description = "ITOPS-PROD to Conn-ITOPS-PROD peering name"
  value       = module.peer_itops_prod_to_conn_itops_prod.peerings["itops_prod_to_conn_itops_prod"].name
}

# Conn-ITOPS-PROD to CX-PROD Peering Outputs
output "conn_itops_prod_to_cx_prod_peering_id" {
  description = "Conn-ITOPS-PROD to CX-PROD peering ID"
  value       = module.peer_conn_itops_prod_to_cx_prod.peerings["conn_itops_prod_to_cx_prod"].id
}

output "conn_itops_prod_to_cx_prod_peering_name" {
  description = "Conn-ITOPS-PROD to CX-PROD peering name"
  value       = module.peer_conn_itops_prod_to_cx_prod.peerings["conn_itops_prod_to_cx_prod"].name
}

# CX-PROD to Conn-ITOPS-PROD Peering Outputs
output "cx_prod_to_conn_itops_prod_peering_id" {
  description = "CX-PROD to Conn-ITOPS-PROD peering ID"
  value       = module.peer_cx_prod_to_conn_itops_prod.peerings["cx_prod_to_conn_itops_prod"].id
}

output "cx_prod_to_conn_itops_prod_peering_name" {
  description = "CX-PROD to Conn-ITOPS-PROD peering name"
  value       = module.peer_cx_prod_to_conn_itops_prod.peerings["cx_prod_to_conn_itops_prod"].name
}

# Combined Peering Status
output "peering_status" {
  description = "Combined peering status for all connections"
  value = {
    conn_itops_prod_to_itops_prod = {
      id     = module.peer_conn_itops_prod_to_itops_prod.peerings["conn_itops_prod_to_itops_prod"].id
      name   = module.peer_conn_itops_prod_to_itops_prod.peerings["conn_itops_prod_to_itops_prod"].name
      status = "Connected"
    }
    itops_prod_to_conn_itops_prod = {
      id     = module.peer_itops_prod_to_conn_itops_prod.peerings["itops_prod_to_conn_itops_prod"].id
      name   = module.peer_itops_prod_to_conn_itops_prod.peerings["itops_prod_to_conn_itops_prod"].name
      status = "Connected"
    }
    conn_itops_prod_to_cx_prod = {
      id     = module.peer_conn_itops_prod_to_cx_prod.peerings["conn_itops_prod_to_cx_prod"].id
      name   = module.peer_conn_itops_prod_to_cx_prod.peerings["conn_itops_prod_to_cx_prod"].name
      status = "Connected"
    }
    cx_prod_to_conn_itops_prod = {
      id     = module.peer_cx_prod_to_conn_itops_prod.peerings["cx_prod_to_conn_itops_prod"].id
      name   = module.peer_cx_prod_to_conn_itops_prod.peerings["cx_prod_to_conn_itops_prod"].name
      status = "Connected"
    }
  }
}

# All Peerings Map
output "all_peerings" {
  description = "All VNet peerings configuration"
  value = {
    conn_itops_prod_to_itops_prod = module.peer_conn_itops_prod_to_itops_prod.peerings
    itops_prod_to_conn_itops_prod = module.peer_itops_prod_to_conn_itops_prod.peerings
    conn_itops_prod_to_cx_prod    = module.peer_conn_itops_prod_to_cx_prod.peerings
    cx_prod_to_conn_itops_prod    = module.peer_cx_prod_to_conn_itops_prod.peerings
  }
}

# VNet Information
output "vnet_info" {
  description = "Virtual network information"
  value = {
    conn_itops_prod = {
      id   = data.azurerm_virtual_network.vnet_conn_itops_prod.id
      name = data.azurerm_virtual_network.vnet_conn_itops_prod.name
      cidr = data.azurerm_virtual_network.vnet_conn_itops_prod.address_space
    }
    itops_prod = {
      id   = data.azurerm_virtual_network.vnet_itops_prod.id
      name = data.azurerm_virtual_network.vnet_itops_prod.name
      cidr = data.azurerm_virtual_network.vnet_itops_prod.address_space
    }
    cx_prod = {
      id   = data.azurerm_virtual_network.vnet_cx_prod.id
      name = data.azurerm_virtual_network.vnet_cx_prod.name
      cidr = data.azurerm_virtual_network.vnet_cx_prod.address_space
    }
  }
}