locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

#--------------------- Connectivity ITOPS (NPROD) ↔ HUB NPROD ----------------------------#

# HUB (vnet-nprod) to conn-itops (vnet-conn-itops-nprod)
module "peer_nprod_to_itops_conn_nprod" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.peer_nprod_to_nprd
  }

  depends_on = [
    data.azurerm_resource_group.nprod_hub_rg,
    data.azurerm_resource_group.conn_itops_nprod_rg,
    data.azurerm_virtual_network.nprod_hub_vnet,
    data.azurerm_virtual_network.vnet_conn_itops_nprod
  ]

  peerings = {
    nprod_hub_to_conn_itops_nprod = {
      peering_name                  = "hub-nprod-to-conn-itops-nprod"
      resource_group_name           = data.azurerm_virtual_network.nprod_hub_vnet.resource_group_name
      virtual_network_name          = data.azurerm_virtual_network.nprod_hub_vnet.name
      remote_virtual_network_id     = data.azurerm_virtual_network.vnet_conn_itops_nprod.id
      allow_virtual_network_access  = true
      allow_forwarded_traffic       = true
    }
  }
}

# conn-itops (vnet-conn-itops-nprod) to HUB (vnet-nprod)
module "peer_itops_conn_nprod_to_nprod" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.peer_conn_from_itops
  }

  depends_on = [
    module.peer_nprod_to_itops_conn_nprod,
    data.azurerm_resource_group.conn_itops_nprod_rg,
    data.azurerm_resource_group.nprod_hub_rg,
    data.azurerm_virtual_network.vnet_conn_itops_nprod,
    data.azurerm_virtual_network.nprod_hub_vnet
  ]

  peerings = {
    conn_itops_nprod_to_nprod_hub = {
      peering_name                  = "conn-itops-nprod-to-hub-nprod"
      resource_group_name           = data.azurerm_virtual_network.vnet_conn_itops_nprod.resource_group_name
      virtual_network_name          = data.azurerm_virtual_network.vnet_conn_itops_nprod.name
      remote_virtual_network_id     = data.azurerm_virtual_network.nprod_hub_vnet.id
      allow_virtual_network_access  = true
      allow_forwarded_traffic       = true
    }
  }
}

# Consolidated VNet Peering Configuration

# NPROD Hub-to-NPRD Spoke Peering
module "peer_nprod_to_nprd" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for Hub subscription
  providers = {
    azurerm = azurerm.peer_nprod_to_nprd
  }
  
  # Ensure resource groups and VNets exist first
  depends_on = [
    data.azurerm_resource_group.nprod_hub_rg,
    data.azurerm_resource_group.nprd_spoke_rg,
    data.azurerm_virtual_network.nprod_hub_vnet,
    data.azurerm_virtual_network.nprd_spoke_vnet
  ]
  
  peerings = {
    nprod_hub_to_nprd_spoke = {
      peering_name                = "peer-nprod-to-nprd"
      resource_group_name         = data.azurerm_virtual_network.nprod_hub_vnet.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.nprod_hub_vnet.name
      remote_virtual_network_id   = data.azurerm_virtual_network.nprd_spoke_vnet.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

# NPRD Spoke-to-NPROD Hub Peering
module "peer_nprd_to_nprod" {
  source = "../../../../module/azure/vnet-peering"
  
  # Use the correct provider for Spoke subscription
  providers = {
    azurerm = azurerm.peer_nprd_to_nprod
  }
  
  # Ensure this runs after nprod hub-to-nprd spoke peering AND all dependencies
  depends_on = [
    module.peer_nprod_to_nprd,
    data.azurerm_resource_group.nprod_hub_rg,
    data.azurerm_resource_group.nprd_spoke_rg,
    data.azurerm_virtual_network.nprod_hub_vnet,
    data.azurerm_virtual_network.nprd_spoke_vnet
  ]
  
  peerings = {
    nprd_spoke_to_nprod_hub = {
      peering_name                = "peer-nprd-to-nprod"
      resource_group_name         = data.azurerm_virtual_network.nprd_spoke_vnet.resource_group_name
      virtual_network_name        = data.azurerm_virtual_network.nprd_spoke_vnet.name
      remote_virtual_network_id   = data.azurerm_virtual_network.nprod_hub_vnet.id
      allow_virtual_network_access = true
      allow_forwarded_traffic     = true
    }
  }
}

#----------------------------- PEERING B/W NPROD CONN & NPROD BIGDATA   ----------------------------

# NPROD Conn to NPROD BigData
module "peer_nprod_conn_to_nprod_bg" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for Hub subscription
  providers = {
    azurerm = azurerm.peer_nprod_to_nprd # Provider for sub-connectivity
  }

  # Ensure resource groups and VNets exist first
  depends_on = [
    data.azurerm_resource_group.nprod_hub_rg,
    data.azurerm_resource_group.rg_bg_nprod,
    data.azurerm_virtual_network.nprod_hub_vnet,
    data.azurerm_virtual_network.vnet_bg_nprod
  ]

  peerings = {
    conn-nprod-to-bd-nprod = {
      peering_name                 = "hub-nprod-to-bd-nprod"
      resource_group_name          = data.azurerm_virtual_network.nprod_hub_vnet.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.nprod_hub_vnet.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_bg_nprod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# NPROD BigData to NPROD Conn
module "peer_nprod_bg_to_nprod_conn" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for Spoke subscription
  providers = {
    azurerm = azurerm.sub_bigdata
  }

  # Ensure this runs after nprod hub-to-nprd spoke peering AND all dependencies
  depends_on = [
    module.peer_nprod_conn_to_nprod_bg,
    data.azurerm_resource_group.rg_bg_nprod,
    data.azurerm_resource_group.nprod_hub_rg,
    data.azurerm_virtual_network.vnet_bg_nprod,
    data.azurerm_virtual_network.nprod_hub_vnet
  ]

  peerings = {
    bd-nprod-to-hub-nprod = {
      peering_name                 = "bd-nprod-to-hub-nprod"
      resource_group_name          = data.azurerm_virtual_network.vnet_bg_nprod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_bg_nprod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.nprod_hub_vnet.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}
#---------------------QA and Connectivity sub----------------------------#
# NPROD Conn to QA 
module "peer_nprod_conn_to_qa" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for Hub subscription
  providers = {
    azurerm = azurerm.peer_nprod_to_nprd # Provider for sub-connectivity
  }

  # Ensure resource groups and VNets exist first
  depends_on = [
    data.azurerm_resource_group.nprod_hub_rg,
    data.azurerm_resource_group.rg_qa,
    data.azurerm_virtual_network.nprod_hub_vnet,
    data.azurerm_virtual_network.qa_vnet
  ]

  peerings = {
    conn-nprod-to-qa = {
      peering_name                 = "hub-nprod-to-qa"
      resource_group_name          = data.azurerm_virtual_network.nprod_hub_vnet.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.nprod_hub_vnet.name
      remote_virtual_network_id    = data.azurerm_virtual_network.qa_vnet.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# QA to NPROD Conn (reverse direction)
module "peer_qa_to_nprod_conn" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for Spoke subscription
  providers = {
    azurerm = azurerm.sub_qa
  }

  # Ensure this runs after nprod hub-to-qa peering AND all dependencies
  depends_on = [
    module.peer_nprod_conn_to_qa,
    data.azurerm_resource_group.rg_qa,
    data.azurerm_resource_group.nprod_hub_rg,
    data.azurerm_virtual_network.qa_vnet,
    data.azurerm_virtual_network.nprod_hub_vnet
  ]

  peerings = {
    qa-to-hub-nprod = {
      peering_name                 = "qa-to-hub-nprod"
      resource_group_name          = data.azurerm_virtual_network.qa_vnet.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.qa_vnet.name
      remote_virtual_network_id    = data.azurerm_virtual_network.nprod_hub_vnet.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

#---------------------IBDAA NPROD and Connectivity sub----------------------------#

# NPROD Conn to IBDAA NPROD
module "peer_nprod_conn_to_ibdaa_nprod" {
  source = "../../../../module/azure/vnet-peering"

  # Provider for sub-connectivity (NPROD Hub)
  providers = {
    azurerm = azurerm.peer_nprod_to_nprd
  }

  depends_on = [
    data.azurerm_resource_group.nprod_hub_rg,
    data.azurerm_resource_group.rg_ibdaa_nprod,
    data.azurerm_virtual_network.nprod_hub_vnet,
    data.azurerm_virtual_network.vnet_ibdaa_nprod
  ]

  peerings = {
    conn-nprod-to-ibdaa-nprod = {
      peering_name                 = "hub-nprod-to-ibdaa-nprod"
      resource_group_name          = data.azurerm_virtual_network.nprod_hub_vnet.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.nprod_hub_vnet.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_ibdaa_nprod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# IBDAA NPROD to NPROD Conn
module "peer_ibdaa_nprod_to_nprod_conn" {
  source = "../../../../module/azure/vnet-peering"

  # Provider for IBDAA subscription
  providers = {
    azurerm = azurerm.sub_ibdaa_nprd
  }

  depends_on = [
    module.peer_nprod_conn_to_ibdaa_nprod,
    data.azurerm_resource_group.rg_ibdaa_nprod,
    data.azurerm_resource_group.nprod_hub_rg,
    data.azurerm_virtual_network.vnet_ibdaa_nprod,
    data.azurerm_virtual_network.nprod_hub_vnet
  ]

  peerings = {
    ibdaa-nprod-to-hub-nprod = {
      peering_name                 = "ibdaa-nprod-to-hub-nprod"
      resource_group_name          = data.azurerm_virtual_network.vnet_ibdaa_nprod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.nprod_hub_vnet.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

