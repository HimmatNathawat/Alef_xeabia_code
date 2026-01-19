
# Hub Resource Group
data "azurerm_resource_group" "rg_prod" {
  name     = "rg-prod"
  provider = azurerm.peer_prod_hub
}

# Hub VNet
data "azurerm_virtual_network" "vnet_prod" {
  name                = "vnet-prod"
  resource_group_name = data.azurerm_resource_group.rg_prod.name
  provider            = azurerm.peer_prod_hub
}

# GCC Resource Group
data "azurerm_resource_group" "rg_gcc" {
  name     = "rg-gcc"
  provider = azurerm.sub_gcc_prod
}

# GCC VNet
data "azurerm_virtual_network" "vnet_gcc" {
  name                = "vnet-gcc"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
  provider            = azurerm.sub_gcc_prod
}

# IBDAA Resource Group
data "azurerm_resource_group" "rg_ibdaa_prod" {
  name     = "rg-ibdaa-prod"
  provider = azurerm.sub_ibdaa_prod
}

# IBDAA VNet
data "azurerm_virtual_network" "vnet_ibdaa_prod" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name
  provider            = azurerm.sub_ibdaa_prod
}

# ONLP Resource Group
data "azurerm_resource_group" "rg_onlp" {
  name     = "rg-onlp"
  provider = azurerm.sub_onlp
}

# ONLP VNet
data "azurerm_virtual_network" "vnet_onlp" {
  name                = "vnet-onlp"
  resource_group_name = data.azurerm_resource_group.rg_onlp.name
  provider            = azurerm.sub_onlp
}

# SHARED Resource Group
data "azurerm_resource_group" "rg_shared" {
  name     = "rg-shared"
  provider = azurerm.sub_shared
}

# SHARED VNet
data "azurerm_virtual_network" "vnet_shared" {
  name                = "vnet-shared"
  resource_group_name = data.azurerm_resource_group.rg_shared.name
  provider            = azurerm.sub_shared
}



# ITOPS Production Resource Group
data "azurerm_resource_group" "rg_itops_prod" {
  name     = "rg-itops-prod"
  provider = azurerm.peer_nprod_to_itops
}

# ITOPS Production VNet
data "azurerm_virtual_network" "vnet_itops_prod" {
  name                = "vnet-itops-prod"
  resource_group_name = data.azurerm_resource_group.rg_itops_prod.name
  provider            = azurerm.peer_nprod_to_itops
}

# MOE Production Resource Group
data "azurerm_resource_group" "rg_moe_prod" {
  name     = "rg-moe"
  provider = azurerm.sub_moe
}

# MOE Production VNet
data "azurerm_virtual_network" "vnet_moe_prod" {
  name                = "vnet-moe"
  resource_group_name = data.azurerm_resource_group.rg_moe_prod.name
  provider            = azurerm.sub_moe
}

data "azurerm_resource_group" "rg_cx_prod" {
  name     = "rg-cx-prd"
  provider = azurerm.sub_cx
}
data "azurerm_virtual_network" "vnet_cx_prod" {
  name                = "vnet-cx-prd"
  resource_group_name = data.azurerm_resource_group.rg_cx_prod.name
  provider            = azurerm.sub_cx
}

data "azurerm_resource_group" "rg_bg_prod" {
  name     = "rg-bg-prod"
  provider = azurerm.sub_bg_prod
}
data "azurerm_virtual_network" "vnet_bg_prod" {
  name                = "vnet-bg-prod"
  resource_group_name = data.azurerm_resource_group.rg_bg_prod.name
  provider            = azurerm.sub_bg_prod
}
data "azurerm_resource_group" "rg_devops" {
  name     = "rg-devops"
  provider = azurerm.sub_devops
}
data "azurerm_virtual_network" "vnet_devops" {
  name                = "vnet-devops"
  resource_group_name = data.azurerm_resource_group.rg_devops.name
  provider            = azurerm.sub_devops
}
data "azurerm_resource_group" "rg_sec" {
  name = "rg-security"
}
data "azurerm_virtual_network" "vnet_sec" {
  name                = "vnet-sec"
  resource_group_name = data.azurerm_resource_group.rg_sec.name
}

# Connectivity ITOPS PROD
data "azurerm_resource_group" "rg_conn_itops_prod" {
  name     = "rg-conn-itops-prod"
  provider = azurerm.sub_conn_itops_prod
}

data "azurerm_virtual_network" "vnet_conn_itops_prod" {
  name                = "vnet-conn-itops-prod"
  resource_group_name = data.azurerm_resource_group.rg_conn_itops_prod.name
  provider            = azurerm.sub_conn_itops_prod
}

# Data source for CX PROD VNet
data "azurerm_virtual_network" "vnet_cx_prd" {
  name                = "vnet-cx-prd"
  resource_group_name = data.azurerm_resource_group.rg_cx_prd.name
  provider            = azurerm.sub_cx
}

# Data source for CX PROD Resource Group
data "azurerm_resource_group" "rg_cx_prd" {
  name     = "rg-cx-prd"
  provider = azurerm.sub_cx
}

# Jumphost Resource Group
data "azurerm_resource_group" "rg_jumphost" {
  name     = "rg-jumphost-nprod"
  provider = azurerm.peer_prod_hub
}

# Jumphost VNet
data "azurerm_virtual_network" "vnet_jumphost" {
  name                = "vnet-jumphost"
  resource_group_name = data.azurerm_resource_group.rg_jumphost.name
  provider            = azurerm.peer_prod_hub
}

