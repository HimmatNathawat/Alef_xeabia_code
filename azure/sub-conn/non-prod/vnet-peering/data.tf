data "azurerm_resource_group" "conn_itops_nprod_rg" {
  name     = "rg-conn-itops-nprod"
  provider = azurerm.peer_conn_from_itops
}

data "azurerm_virtual_network" "vnet_conn_itops_nprod" {
  name                = "vnet-conn-itops-nprod"
  resource_group_name = data.azurerm_resource_group.conn_itops_nprod_rg.name
  provider            = azurerm.peer_conn_from_itops
}


# Data source for Hub VNet (nprod)
data "azurerm_virtual_network" "nprod_hub_vnet" {
  name                = "vnet-nprod"
  resource_group_name = "rg-nprod"
  provider            = azurerm.peer_nprod_to_nprd
}

# Data source for Spoke VNet (nprd)
data "azurerm_virtual_network" "nprd_spoke_vnet" {
  name                = "vnet-nprd"
  resource_group_name = "rg-nprd"
  provider            = azurerm.peer_nprd_to_nprod
}

# Data source for NPROD BigData Resource Group
data "azurerm_resource_group" "rg_bg_nprod" {
  name     = "rg-bg-nprod"
  provider = azurerm.sub_bigdata
}

# Data source for QA Resource Group
data "azurerm_resource_group" "rg_qa" {
  name     = "rg-qa"
  provider = azurerm.sub_qa
}

# Data source for NPROD Bigdata VNet 
data "azurerm_virtual_network" "vnet_bg_nprod" {
  name                = "vnet-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_bg_nprod.name
  provider            = azurerm.sub_bigdata
}

# Data source for QA VNet
data "azurerm_virtual_network" "qa_vnet" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
  provider            = azurerm.sub_qa
}


# Data source for Hub Resource Group
data "azurerm_resource_group" "nprod_hub_rg" {
  name     = "rg-nprod"
  provider = azurerm.peer_nprod_to_nprd
}

# Data source for Spoke Resource Group
data "azurerm_resource_group" "nprd_spoke_rg" {
  name     = "rg-nprd"
  provider = azurerm.peer_nprd_to_nprod
}

# Data source for IBDAA Resource Group
data "azurerm_resource_group" "rg_ibdaa_nprod" {
  name     = "rg-ibdaa-nprod"
  provider = azurerm.sub_ibdaa_nprd
}

# Data source for IBDAA VNet
data "azurerm_virtual_network" "vnet_ibdaa_nprod" {
  name                = "vnet-ibdaa-nprod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_nprod.name
  provider            = azurerm.sub_ibdaa_nprd
}