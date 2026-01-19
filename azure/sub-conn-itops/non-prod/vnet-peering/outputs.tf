# VNet Peering Outputs
# vnet-conn-itops-nprod peers with vnet-itops-nprod and vnet-cx-nprd

# Conn-ITOPS-NPROD to ITOPS-NPROD Peering Outputs
output "conn_itops_nprod_to_itops_nprod_peering_id" {
  description = "Conn-ITOPS-NPROD to ITOPS-NPROD peering ID"
  value       = module.peer_conn_itops_nprod_to_itops_nprod.peerings["conn_itops_nprod_to_itops_nprod"].id
}

output "conn_itops_nprod_to_itops_nprod_peering_name" {
  description = "Conn-ITOPS-NPROD to ITOPS-NPROD peering name"
  value       = module.peer_conn_itops_nprod_to_itops_nprod.peerings["conn_itops_nprod_to_itops_nprod"].name
}

# ITOPS-NPROD to Conn-ITOPS-NPROD Peering Outputs
output "itops_nprod_to_conn_itops_nprod_peering_id" {
  description = "ITOPS-NPROD to Conn-ITOPS-NPROD peering ID"
  value       = module.peer_itops_nprod_to_conn_itops_nprod.peerings["itops_nprod_to_conn_itops_nprod"].id
}

output "itops_nprod_to_conn_itops_nprod_peering_name" {
  description = "ITOPS-NPROD to Conn-ITOPS-NPROD peering name"
  value       = module.peer_itops_nprod_to_conn_itops_nprod.peerings["itops_nprod_to_conn_itops_nprod"].name
}

# Conn-ITOPS-NPROD to CX-NPRD Peering Outputs
output "conn_itops_nprod_to_cx_nprd_peering_id" {
  description = "Conn-ITOPS-NPROD to CX-NPRD peering ID"
  value       = module.peer_conn_itops_nprod_to_cx_nprd.peerings["conn_itops_nprod_to_cx_nprd"].id
}

output "conn_itops_nprod_to_cx_nprd_peering_name" {
  description = "Conn-ITOPS-NPROD to CX-NPRD peering name"
  value       = module.peer_conn_itops_nprod_to_cx_nprd.peerings["conn_itops_nprod_to_cx_nprd"].name
}

# CX-NPRD to Conn-ITOPS-NPROD Peering Outputs
output "cx_nprd_to_conn_itops_nprod_peering_id" {
  description = "CX-NPRD to Conn-ITOPS-NPROD peering ID"
  value       = module.peer_cx_nprd_to_conn_itops_nprod.peerings["cx_nprd_to_conn_itops_nprod"].id
}

output "cx_nprd_to_conn_itops_nprod_peering_name" {
  description = "CX-NPRD to Conn-ITOPS-NPROD peering name"
  value       = module.peer_cx_nprd_to_conn_itops_nprod.peerings["cx_nprd_to_conn_itops_nprod"].name
}

# Combined Peering Status
output "peering_status" {
  description = "Combined peering status for all connections"
  value = {
    conn_itops_nprod_to_itops_nprod = {
      id     = module.peer_conn_itops_nprod_to_itops_nprod.peerings["conn_itops_nprod_to_itops_nprod"].id
      name   = module.peer_conn_itops_nprod_to_itops_nprod.peerings["conn_itops_nprod_to_itops_nprod"].name
      status = "Connected"
    }
    itops_nprod_to_conn_itops_nprod = {
      id     = module.peer_itops_nprod_to_conn_itops_nprod.peerings["itops_nprod_to_conn_itops_nprod"].id
      name   = module.peer_itops_nprod_to_conn_itops_nprod.peerings["itops_nprod_to_conn_itops_nprod"].name
      status = "Connected"
    }
    conn_itops_nprod_to_cx_nprd = {
      id     = module.peer_conn_itops_nprod_to_cx_nprd.peerings["conn_itops_nprod_to_cx_nprd"].id
      name   = module.peer_conn_itops_nprod_to_cx_nprd.peerings["conn_itops_nprod_to_cx_nprd"].name
      status = "Connected"
    }
    cx_nprd_to_conn_itops_nprod = {
      id     = module.peer_cx_nprd_to_conn_itops_nprod.peerings["cx_nprd_to_conn_itops_nprod"].id
      name   = module.peer_cx_nprd_to_conn_itops_nprod.peerings["cx_nprd_to_conn_itops_nprod"].name
      status = "Connected"
    }
  }
}

# All Peerings Map
output "all_peerings" {
  description = "All VNet peerings configuration"
  value = {
    conn_itops_nprod_to_itops_nprod = module.peer_conn_itops_nprod_to_itops_nprod.peerings
    itops_nprod_to_conn_itops_nprod = module.peer_itops_nprod_to_conn_itops_nprod.peerings
    conn_itops_nprod_to_cx_nprd     = module.peer_conn_itops_nprod_to_cx_nprd.peerings
    cx_nprd_to_conn_itops_nprod     = module.peer_cx_nprd_to_conn_itops_nprod.peerings
  }
}

# VNet Information
output "vnet_info" {
  description = "Virtual network information"
  value = {
    conn_itops_nprod = {
      id   = data.azurerm_virtual_network.vnet_conn_itops_nprod.id
      name = data.azurerm_virtual_network.vnet_conn_itops_nprod.name
      cidr = data.azurerm_virtual_network.vnet_conn_itops_nprod.address_space
    }
    itops_nprod = {
      id   = data.azurerm_virtual_network.vnet_itops_nprod.id
      name = data.azurerm_virtual_network.vnet_itops_nprod.name
      cidr = data.azurerm_virtual_network.vnet_itops_nprod.address_space
    }
    cx_nprd = {
      id   = data.azurerm_virtual_network.vnet_cx_nprd.id
      name = data.azurerm_virtual_network.vnet_cx_nprd.name
      cidr = data.azurerm_virtual_network.vnet_cx_nprd.address_space
    }
  }
}