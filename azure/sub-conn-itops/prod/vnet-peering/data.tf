# Data sources for VNet Peering Configuration - Production

# Resource Groups
data "azurerm_resource_group" "conn_itops_prod_rg" {
  name = "rg-conn-itops-prod"
}

data "azurerm_resource_group" "itops_prod_rg" {
  provider = azurerm.peer_conn_to_itops
  name     = "rg-itops-prod"
}

data "azurerm_resource_group" "cx_prod_rg" {
  provider = azurerm.peer_cx_from_itops
  name     = "rg-cx-prd"
}

# Virtual Networks
data "azurerm_virtual_network" "vnet_conn_itops_prod" {
  name                = "vnet-conn-itops-prod"
  resource_group_name = data.azurerm_resource_group.conn_itops_prod_rg.name
}

data "azurerm_virtual_network" "vnet_itops_prod" {
  provider            = azurerm.peer_conn_to_itops
  name                = "vnet-itops-prod"
  resource_group_name = data.azurerm_resource_group.itops_prod_rg.name
}

data "azurerm_virtual_network" "vnet_cx_prod" {
  provider            = azurerm.peer_cx_from_itops
  name                = "vnet-cx-prd"
  resource_group_name = data.azurerm_resource_group.cx_prod_rg.name
}