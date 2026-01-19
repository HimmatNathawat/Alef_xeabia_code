# Data sources for existing resources
data "azurerm_resource_group" "rg_nprd" {
  name = "rg-nprd"
}

data "azurerm_virtual_network" "vnet_nprd" {
  name                = "vnet-nprd"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

data "azurerm_storage_account" "log_sa" {
  name = "nprdsalog"
  resource_group_name = "rg-nprd"
}

data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}
