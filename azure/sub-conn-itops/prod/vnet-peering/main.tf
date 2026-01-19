locals {
  tags = {
    Purpose     = "itopsconn-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

# VNet Peering Configuration - Production
# vnet-conn-itops-prod peers with vnet-itops-prod and vnet-cx-prod

# Peering 1: vnet-conn-itops-prod to vnet-itops-prod
module "peer_conn_itops_prod_to_itops_prod" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for connectivity subscription
  providers = {
    azurerm = azurerm.peer_conn_from_itops
  }
  
  # Ensure resource groups and VNets exist first
  depends_on = [
    data.azurerm_resource_group.conn_itops_prod_rg,
    data.azurerm_resource_group.itops_prod_rg,
    data.azurerm_virtual_network.vnet_conn_itops_prod,
    data.azurerm_virtual_network.vnet_itops_prod
  ]
  
  peerings = {
    conn_itops_prod_to_itops_prod = {
      peering_name                = "peer-conn-itops-prod-to-itops-prod"
      resource_group_name         = data.azurerm_virtual_network.vnet_conn_itops_prod.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.vnet_conn_itops_prod.name
      remote_virtual_network_id   = data.azurerm_virtual_network.vnet_itops_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

# Peering 2: vnet-itops-prod to vnet-conn-itops-prod (reverse direction)
module "peer_itops_prod_to_conn_itops_prod" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for itops subscription
  providers = {
    azurerm = azurerm.peer_conn_to_itops
  }
  
  # Ensure this runs after the first peering
  depends_on = [
    module.peer_conn_itops_prod_to_itops_prod,
    data.azurerm_resource_group.itops_prod_rg,
    data.azurerm_resource_group.conn_itops_prod_rg,
    data.azurerm_virtual_network.vnet_itops_prod,
    data.azurerm_virtual_network.vnet_conn_itops_prod
  ]
  
  peerings = {
    itops_prod_to_conn_itops_prod = {
      peering_name                = "peer-itops-prod-to-conn-itops-prod"
      resource_group_name         = data.azurerm_virtual_network.vnet_itops_prod.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.vnet_itops_prod.name
      remote_virtual_network_id   = data.azurerm_virtual_network.vnet_conn_itops_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

# Peering 3: vnet-conn-itops-prod to vnet-cx-prod
module "peer_conn_itops_prod_to_cx_prod" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for connectivity subscription
  providers = {
    azurerm = azurerm.peer_conn_from_itops
  }
  
  # Ensure resource groups and VNets exist first
  depends_on = [
    data.azurerm_resource_group.conn_itops_prod_rg,
    data.azurerm_resource_group.cx_prod_rg,
    data.azurerm_virtual_network.vnet_conn_itops_prod,
    data.azurerm_virtual_network.vnet_cx_prod
  ]
  
  peerings = {
    conn_itops_prod_to_cx_prod = {
      peering_name                = "peer-conn-itops-prod-to-cx-prod"
      resource_group_name         = data.azurerm_virtual_network.vnet_conn_itops_prod.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.vnet_conn_itops_prod.name
      remote_virtual_network_id   = data.azurerm_virtual_network.vnet_cx_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

# Peering 4: vnet-cx-prod to vnet-conn-itops-prod (reverse direction)
module "peer_cx_prod_to_conn_itops_prod" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for cx subscription
  providers = {
    azurerm = azurerm.peer_cx_from_itops
  }
  
  # Ensure this runs after the third peering
  depends_on = [
    module.peer_conn_itops_prod_to_cx_prod,
    data.azurerm_resource_group.cx_prod_rg,
    data.azurerm_resource_group.conn_itops_prod_rg,
    data.azurerm_virtual_network.vnet_cx_prod,
    data.azurerm_virtual_network.vnet_conn_itops_prod
  ]
  
  peerings = {
    cx_prod_to_conn_itops_prod = {
      peering_name                = "peer-cx-prod-to-conn-itops-prod"
      resource_group_name         = data.azurerm_virtual_network.vnet_cx_prod.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.vnet_cx_prod.name
      remote_virtual_network_id   = data.azurerm_virtual_network.vnet_conn_itops_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}