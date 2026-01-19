locals {
  tags = {
    Purpose     = "itopsconn-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# VNet Peering Configuration
# vnet-conn-itops-nprod peers with vnet-itops-nprod and vnet-cx-nprd

# Peering 1: vnet-conn-itops-nprod to vnet-itops-nprod
module "peer_conn_itops_nprod_to_itops_nprod" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for connectivity subscription
  providers = {
    azurerm = azurerm.peer_conn_from_itops
  }
  
  # Ensure resource groups and VNets exist first
  depends_on = [
    data.azurerm_resource_group.conn_itops_nprod_rg,
    data.azurerm_resource_group.itops_nprod_rg,
    data.azurerm_virtual_network.vnet_conn_itops_nprod,
    data.azurerm_virtual_network.vnet_itops_nprod
  ]
  
  peerings = {
    conn_itops_nprod_to_itops_nprod = {
      peering_name                = "peer-conn-itops-nprod-to-itops-nprod"
      resource_group_name         = data.azurerm_virtual_network.vnet_conn_itops_nprod.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.vnet_conn_itops_nprod.name
      remote_virtual_network_id   = data.azurerm_virtual_network.vnet_itops_nprod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

# Peering 2: vnet-itops-nprod to vnet-conn-itops-nprod (reverse direction)
module "peer_itops_nprod_to_conn_itops_nprod" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for itops subscription
  providers = {
    azurerm = azurerm.peer_conn_to_itops
  }
  
  # Ensure this runs after the first peering
  depends_on = [
    module.peer_conn_itops_nprod_to_itops_nprod,
    data.azurerm_resource_group.itops_nprod_rg,
    data.azurerm_resource_group.conn_itops_nprod_rg,
    data.azurerm_virtual_network.vnet_itops_nprod,
    data.azurerm_virtual_network.vnet_conn_itops_nprod
  ]
  
  peerings = {
    itops_nprod_to_conn_itops_nprod = {
      peering_name                = "peer-itops-nprod-to-conn-itops-nprod"
      resource_group_name         = data.azurerm_virtual_network.vnet_itops_nprod.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.vnet_itops_nprod.name
      remote_virtual_network_id   = data.azurerm_virtual_network.vnet_conn_itops_nprod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

# Peering 3: vnet-conn-itops-nprod to vnet-cx-nprd
module "peer_conn_itops_nprod_to_cx_nprd" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for connectivity subscription
  providers = {
    azurerm = azurerm.peer_conn_from_itops
  }
  
  # Ensure resource groups and VNets exist first
  depends_on = [
    data.azurerm_resource_group.conn_itops_nprod_rg,
    data.azurerm_resource_group.cx_nprd_rg,
    data.azurerm_virtual_network.vnet_conn_itops_nprod,
    data.azurerm_virtual_network.vnet_cx_nprd
  ]
  
  peerings = {
    conn_itops_nprod_to_cx_nprd = {
      peering_name                = "peer-conn-itops-nprod-to-cx-nprd"
      resource_group_name         = data.azurerm_virtual_network.vnet_conn_itops_nprod.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.vnet_conn_itops_nprod.name
      remote_virtual_network_id   = data.azurerm_virtual_network.vnet_cx_nprd.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

# Peering 4: vnet-cx-nprd to vnet-conn-itops-nprod (reverse direction)
module "peer_cx_nprd_to_conn_itops_nprod" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for cx subscription
  providers = {
    azurerm = azurerm.peer_cx_from_itops
  }
  
  # Ensure this runs after the third peering
  depends_on = [
    module.peer_conn_itops_nprod_to_cx_nprd,
    data.azurerm_resource_group.cx_nprd_rg,
    data.azurerm_resource_group.conn_itops_nprod_rg,
    data.azurerm_virtual_network.vnet_cx_nprd,
    data.azurerm_virtual_network.vnet_conn_itops_nprod
  ]
  
  peerings = {
    cx_nprd_to_conn_itops_nprod = {
      peering_name                = "peer-cx-nprd-to-conn-itops-nprod"
      resource_group_name         = data.azurerm_virtual_network.vnet_cx_nprd.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.vnet_cx_nprd.name
      remote_virtual_network_id   = data.azurerm_virtual_network.vnet_conn_itops_nprod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

# Peering 5: vnet-conn-itops-nprod to vnet-conn-itops-prod
module "peer_conn_itops_nprod_to_conn_itops_prod" {
  source = "../../../../module/azure/vnet-peering"

  # Both VNets are in the connectivity subscription
  providers = {
    azurerm = azurerm.sub_itops_conn
  }

  depends_on = [
    data.azurerm_resource_group.conn_itops_nprod_rg,
    data.azurerm_resource_group.conn_itops_prod_rg,
    data.azurerm_virtual_network.vnet_conn_itops_nprod,
    data.azurerm_virtual_network.vnet_conn_itops_prod
  ]

  peerings = {
    conn_itops_nprod_to_conn_itops_prod = {
      peering_name                  = "peer-conn-itops-nprod-to-conn-itops-prod"
      resource_group_name           = data.azurerm_virtual_network.vnet_conn_itops_nprod.resource_group_name
      virtual_network_name          = data.azurerm_virtual_network.vnet_conn_itops_nprod.name
      remote_virtual_network_id     = data.azurerm_virtual_network.vnet_conn_itops_prod.id
      allow_virtual_network_access  = true
      allow_forwarded_traffic       = true
    }
  }
}

# Peering 6: vnet-conn-itops-prod to vnet-conn-itops-nprod (reverse direction)
module "peer_conn_itops_prod_to_conn_itops_nprod" {
  source = "../../../../module/azure/vnet-peering"

  # Same subscription/provider alias
  providers = {
    azurerm = azurerm.sub_itops_conn
  }

  depends_on = [
    module.peer_conn_itops_nprod_to_conn_itops_prod,
    data.azurerm_resource_group.conn_itops_prod_rg,
    data.azurerm_resource_group.conn_itops_nprod_rg,
    data.azurerm_virtual_network.vnet_conn_itops_prod,
    data.azurerm_virtual_network.vnet_conn_itops_nprod
  ]

  peerings = {
    conn_itops_prod_to_conn_itops_nprod = {
      peering_name                  = "peer-conn-itops-prod-to-conn-itops-nprod"
      resource_group_name           = data.azurerm_virtual_network.vnet_conn_itops_prod.resource_group_name
      virtual_network_name          = data.azurerm_virtual_network.vnet_conn_itops_prod.name
      remote_virtual_network_id     = data.azurerm_virtual_network.vnet_conn_itops_nprod.id
      allow_virtual_network_access  = true
      allow_forwarded_traffic       = true
    }
  }
}
