# Data sources for existing resources
data "azurerm_resource_group" "rg_qa" {
  name = "rg-qa"
}

data "azurerm_virtual_network" "vnet_qa" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
}

data "azurerm_storage_account" "log_sa" {
  name = "salogqa"
  resource_group_name = "rg-qa"
}

data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}
