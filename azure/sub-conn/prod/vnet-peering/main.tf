locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

#---------------------- HUB ↔ GCC PROD ----------------------#

# Hub to GCC
module "peer_prod_to_gcc" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_gcc
  ]

  peerings = {
    prod_hub_to_gcc = {
      peering_name                 = "peer-prod-to-gcc"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_gcc.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# GCC to Hub
module "peer_gcc_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.sub_gcc_prod
  }

  depends_on = [
    module.peer_prod_to_gcc,
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_gcc
  ]

  peerings = {
    gcc_to_prod_hub = {
      peering_name                 = "peer-gcc-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_gcc.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_gcc.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

#---------------------- HUB ↔ IBDAA PROD ----------------------#

# Hub to IBDAA
module "peer_prod_to_ibdaa" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_ibdaa_prod
  ]

  peerings = {
    prod_hub_to_ibdaa = {
      peering_name                 = "peer-prod-to-ibdaa"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_ibdaa_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# IBDAA to Hub
module "peer_ibdaa_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.sub_ibdaa_prod
  }

  depends_on = [
    module.peer_prod_to_ibdaa,
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_ibdaa_prod
  ]

  peerings = {
    ibdaa_to_prod_hub = {
      peering_name                 = "peer-ibdaa-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_ibdaa_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_ibdaa_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

#---------------------- HUB ↔ ONLP PROD ----------------------#

# Hub to ONLP
module "peer_prod_to_onlp" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_onlp
  ]

  peerings = {
    prod_hub_to_onlp = {
      peering_name                 = "peer-prod-to-onlp"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_onlp.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# ONLP to Hub
module "peer_onlp_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.sub_onlp
  }

  depends_on = [
    module.peer_prod_to_onlp,
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_onlp
  ]

  peerings = {
    onlp_to_prod_hub = {
      peering_name                 = "peer-onlp-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_onlp.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_onlp.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

#---------------------- HUB ↔ SHARED PROD ----------------------#

# Hub to SHARED
module "peer_prod_to_shared" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_shared
  ]

  peerings = {
    prod_hub_to_shared = {
      peering_name                 = "peer-prod-to-shared"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_shared.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# SHARED to Hub
module "peer_shared_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.sub_shared
  }

  depends_on = [
    module.peer_prod_to_shared,
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_shared
  ]

  peerings = {
    shared_to_prod_hub = {
      peering_name                 = "peer-shared-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_shared.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_shared.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}



#---------------------- HUB ↔ MOE PROD ----------------------#

# Hub to MOE
module "peer_prod_to_moe_prod" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for Hub subscription
  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  # Ensure resource groups and VNets exist first
  depends_on = [
    data.azurerm_resource_group.rg_prod,
    data.azurerm_resource_group.rg_moe_prod,
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_moe_prod
  ]

  peerings = {
    prod_hub_to_moe = {
      peering_name                 = "peer-prod-to-moe"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_moe_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# MOE to Hub
module "peer_moe_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for MOE subscription
  providers = {
    azurerm = azurerm.sub_moe
  }

  # Ensure this runs after hub-to-moe peering AND all dependencies
  depends_on = [
    module.peer_prod_to_moe_prod,
    data.azurerm_resource_group.rg_moe_prod,
    data.azurerm_resource_group.rg_prod,
    data.azurerm_virtual_network.vnet_moe_prod,
    data.azurerm_virtual_network.vnet_prod
  ]

  peerings = {
    moe_to_prod_hub = {
      peering_name                 = "peer-moe-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_moe_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_moe_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

#---------------------- HUB ↔ SEC ----------------------#

module "peer_prod_to_sec" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for SEC subscription
  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    data.azurerm_resource_group.rg_prod,
    data.azurerm_resource_group.rg_sec,
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_sec
  ]

  peerings = {
    prod_hub_to_sec = {
      peering_name                 = "peer-prod-to-sec"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_sec.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }

}

# SEC to Hub
module "peer_sec_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for SEC subscription
  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    module.peer_prod_to_sec,
    data.azurerm_resource_group.rg_sec,
    data.azurerm_resource_group.rg_prod,
    data.azurerm_virtual_network.vnet_sec,
    data.azurerm_virtual_network.vnet_prod
  ]

  peerings = {
    sec_to_prod_hub = {
      peering_name                 = "peer-sec-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_sec.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_sec.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

##---------------------- HUB ↔ vnet devops ----------------------#

# Hub to devops
module "peer_prod_to_devops" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for devops subscription
  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    data.azurerm_resource_group.rg_prod,
    data.azurerm_resource_group.rg_devops,
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_devops
  ]

  peerings = {
    prod_hub_to_devops = {
      peering_name                 = "peer-prod-to-devops"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_devops.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# devops to Hub
module "peer_devops_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for devops subscription
  providers = {
    azurerm = azurerm.sub_devops
  }

  depends_on = [
    module.peer_prod_to_devops,
    data.azurerm_resource_group.rg_devops,
    data.azurerm_resource_group.rg_prod,
    data.azurerm_virtual_network.vnet_devops,
    data.azurerm_virtual_network.vnet_prod
  ]

  peerings = {
    devops_to_prod_hub = {
      peering_name                 = "peer-devops-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_devops.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_devops.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

##---------------------- HUB ↔ bg-prod ----------------------#

# Hub to bg-prod
module "peer_prod_to_bg_prod" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for bg-prod subscription
  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    data.azurerm_resource_group.rg_prod,
    data.azurerm_resource_group.rg_bg_prod,
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_bg_prod
  ]

  peerings = {
    prod_hub_to_bg_prod = {
      peering_name                 = "peer-prod-to-bg-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_bg_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}


# bg-prod to Hub
module "peer_bg_prod_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  # Use the correct provider for bg-prod subscription
  providers = {
    azurerm = azurerm.sub_bg_prod
  }

  depends_on = [
    module.peer_prod_to_bg_prod,
    data.azurerm_resource_group.rg_bg_prod,
    data.azurerm_resource_group.rg_prod,
    data.azurerm_virtual_network.vnet_bg_prod,
    data.azurerm_virtual_network.vnet_prod
  ]

  peerings = {
    bg_prod_to_prod_hub = {
      peering_name                 = "peer-bg-prod-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_bg_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_bg_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

#---------------------- HUB ↔ CONN-ITOPS PROD ----------------------#

# Hub (vnet-prod) to conn-itops (vnet-conn-itops-prod)
module "peer_prod_to_conn_itops_prod" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_conn_itops_prod
  ]

  peerings = {
    prod_hub_to_conn_itops_prod = {
      peering_name                 = "peer-prod-to-conn-itops-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_conn_itops_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# conn-itops (vnet-conn-itops-prod) to Hub (vnet-prod)
module "peer_conn_itops_prod_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.sub_conn_itops_prod
  }

  depends_on = [
    module.peer_prod_to_conn_itops_prod,
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_conn_itops_prod
  ]

  peerings = {
    conn_itops_prod_to_prod_hub = {
      peering_name                 = "peer-conn-itops-prod-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_conn_itops_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_conn_itops_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

#---------------------- HUB ↔ JUMPHOST ----------------------#

# Hub to Jumphost
module "peer_prod_to_jumphost" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_jumphost
  ]

  peerings = {
    prod_to_jumphost = {
      peering_name                 = "peer-prod-to-jumphost"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_jumphost.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# Jumphost to Hub
module "peer_jumphost_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  providers = {
    azurerm = azurerm.peer_prod_hub
  }

  depends_on = [
    module.peer_prod_to_jumphost,
    data.azurerm_virtual_network.vnet_prod,
    data.azurerm_virtual_network.vnet_jumphost
  ]

  peerings = {
    jumphost_to_prod = {
      peering_name                 = "peer-jumphost-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_jumphost.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_jumphost.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

#--------------------- CX-PRD and Conn PROD VNet Peering ----------------------------#

# CX-PRD (vnet-cx-prd) to PROD (vnet-prod)
module "peer_cx_prd_to_prod" {
  source = "../../../../module/azure/vnet-peering"

  # Provider for CX-PRD subscription
  providers = {
    azurerm = azurerm.sub_cx
  }

  depends_on = [
    data.azurerm_virtual_network.vnet_cx_prd,
    data.azurerm_virtual_network.vnet_prod
  ]

  peerings = {
    cx-prd-to-prod = {
      peering_name                 = "peer-cx-prd-to-prod"
      resource_group_name          = data.azurerm_virtual_network.vnet_cx_prd.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_cx_prd.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_prod.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

# PROD (vnet-prod) to CX-PRD (vnet-cx-prd)
module "peer_prod_to_cx_prd" {
  source = "../../../../module/azure/vnet-peering"

  # Provider for PROD subscription
  providers = {
    azurerm = azurerm.sub_connectivity
  }

  depends_on = [
    module.peer_cx_prd_to_prod,
    data.azurerm_virtual_network.vnet_cx_prd,
    data.azurerm_virtual_network.vnet_prod
  ]
 
  peerings = {
    prod-to-cx-prd = {
      peering_name                 = "peer-prod-to-cx-prd"
      resource_group_name          = data.azurerm_virtual_network.vnet_prod.resource_group_name
      virtual_network_name         = data.azurerm_virtual_network.vnet_prod.name
      remote_virtual_network_id    = data.azurerm_virtual_network.vnet_cx_prd.id
      allow_virtual_network_access = true
      allow_forwarded_traffic      = true
    }
  }
}

