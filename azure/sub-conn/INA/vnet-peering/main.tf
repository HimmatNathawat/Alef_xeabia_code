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
module "peer_ina_to_idn" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for connectivity subscription
  providers = {
    azurerm = azurerm.peer_idn_to_ina
  }
  
  # Ensure resource groups and VNets exist first
  depends_on = [
    data.azurerm_resource_group.rg_ina,
    data.azurerm_resource_group.idn_rg,
    data.azurerm_virtual_network.vnet_ina,
    data.azurerm_virtual_network.vnet_idn
  ]
  
  peerings = {
    ina_to_idn = {
      peering_name                = "peer-ina-to-idn"
      resource_group_name         = data.azurerm_virtual_network.vnet_ina.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.vnet_ina.name
      remote_virtual_network_id   = data.azurerm_virtual_network.vnet_idn.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

# Peering 2: vnet-itops-nprod to vnet-conn-itops-nprod (reverse direction)
module "peer_idn_to_ina" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for itops subscription
  providers = {
    azurerm = azurerm.peer_ina_to_idn
  }
  
  # Ensure this runs after the first peering
  depends_on = [
    module.peer_ina_to_idn,
    data.azurerm_resource_group.idn_rg,
    data.azurerm_resource_group.rg_ina,
    data.azurerm_virtual_network.vnet_idn,
    data.azurerm_virtual_network.vnet_ina
  ]
  
  peerings = {
    idn_to_ina = {
      peering_name                = "peer-idn-to-ina"
      resource_group_name         = data.azurerm_virtual_network.vnet_idn.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.vnet_idn.name
      remote_virtual_network_id   = data.azurerm_virtual_network.vnet_ina.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

#--------------------- INA and DEVOPS VNet Peering ----------------------------#

# INA (vnet-ina) to DEVOPS (vnet-devops)
module "peer_ina_to_devops" {
  source = "../../../../module/azure/vnet-peering"

  # Provider for INA subscription
  providers = {
    azurerm = azurerm.sub_connectivity
  }

  depends_on = [
    data.azurerm_resource_group.rg_ina,
    data.azurerm_resource_group.rg_devops,
    data.azurerm_virtual_network.vnet_ina,
    data.azurerm_virtual_network.vnet_devops
  ]

  peerings = {
    ina-to-devops = {
      peering_name                 = "peer-ina-to-devops"
      resource_group_name          = data.azurerm_virtual_network.vnet_ina.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_ina.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_devops.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# DEVOPS (vnet-devops) to INA (vnet-ina)
module "peer_devops_to_ina" {
  source = "../../../../module/azure/vnet-peering"

  # Provider for DEVOPS subscription
  providers = {
    azurerm = azurerm.sub_devops
  }

  depends_on = [
    module.peer_ina_to_devops,
    data.azurerm_resource_group.rg_ina,
    data.azurerm_resource_group.rg_devops,
    data.azurerm_virtual_network.vnet_ina,
    data.azurerm_virtual_network.vnet_devops
  ]

  peerings = {
    devops-to-ina = {
      peering_name                 = "peer-devops-to-ina"
      resource_group_name          = data.azurerm_virtual_network.vnet_devops.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_devops.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_ina.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

