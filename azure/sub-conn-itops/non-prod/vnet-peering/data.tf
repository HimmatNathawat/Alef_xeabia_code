# Data sources for VNet Peering Configuration

# Resource Groups
data "azurerm_resource_group" "conn_itops_nprod_rg" {
  name = "rg-conn-itops-nprod"
}

data "azurerm_resource_group" "itops_nprod_rg" {
  provider = azurerm.peer_conn_to_itops
  name     = "rg-itops-nprod"
}

data "azurerm_resource_group" "cx_nprd_rg" {
  provider = azurerm.peer_cx_from_itops
  name     = "rg-cx-nprd"
}

# Virtual Networks
data "azurerm_virtual_network" "vnet_conn_itops_nprod" {
  name                = "vnet-conn-itops-nprod"
  resource_group_name = data.azurerm_resource_group.conn_itops_nprod_rg.name
}

data "azurerm_virtual_network" "vnet_itops_nprod" {
  provider            = azurerm.peer_conn_to_itops
  name                = "vnet-itops-nprod"
  resource_group_name = data.azurerm_resource_group.itops_nprod_rg.name
}

data "azurerm_virtual_network" "vnet_cx_nprd" {
  provider            = azurerm.peer_cx_from_itops
  name                = "vnet-cx-nprd"
  resource_group_name = data.azurerm_resource_group.cx_nprd_rg.name
}

# =========================
# Connectivity – PROD
# =========================

data "azurerm_resource_group" "conn_itops_prod_rg" {
  name     = "rg-conn-itops-prod"
  provider = azurerm.sub_itops_conn
}

data "azurerm_virtual_network" "vnet_conn_itops_prod" {
  name                = "vnet-conn-itops-prod"
  resource_group_name = data.azurerm_resource_group.conn_itops_prod_rg.name
  provider            = azurerm.sub_itops_conn
}
