# Data sources for VNet Peering Configuration

# Resource Groups
data "azurerm_resource_group" "rg_ina" {
  provider = azurerm.peer_idn_to_ina
  name = "rg-ina"
}

# Virtual Networks
data "azurerm_virtual_network" "vnet_ina" {
  provider = azurerm.peer_idn_to_ina
  name                = "vnet-ina"
  resource_group_name = data.azurerm_resource_group.rg_ina.name
}

data "azurerm_virtual_network" "vnet_idn" {
  provider = azurerm.peer_ina_to_idn
  name                = "vnet-idn"
  resource_group_name = data.azurerm_resource_group.idn_rg.name
}
data "azurerm_resource_group" "idn_rg" {
  provider = azurerm.peer_ina_to_idn
  name     = "rg-idn"
}

# # Data source for INA VNet
# data "azurerm_virtual_network" "vnet_ina" {
#   name                = "vnet-ina"
#   resource_group_name = "rg-ina"
#   provider            = azurerm.sub_connectivity
# }

# # Data source for INA Resource Group
# data "azurerm_resource_group" "rg_ina" {
#   name     = "rg-ina"
#   provider = azurerm.sub_connectivity
# }

# Data source for DevOps VNet
data "azurerm_virtual_network" "vnet_devops" {
  name                = "vnet-devops"
  resource_group_name = "rg-devops"
  provider            = azurerm.sub_devops
}

# Data source for Devops Resource Group
data "azurerm_resource_group" "rg_devops" {
  name     = "rg-devops"
  provider = azurerm.sub_devops
}