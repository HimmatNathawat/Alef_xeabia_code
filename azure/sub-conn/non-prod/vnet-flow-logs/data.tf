# Data sources for existing resources

# Resource Group
data "azurerm_resource_group" "rg_nprod" {
  name = "rg-nprod"
}

# Virtual Network
data "azurerm_virtual_network" "vnet_nprod" {
  name                = "vnet-nprod"
  resource_group_name = data.azurerm_resource_group.rg_nprod.name
}

# Storage Account in sub-devops for flow logs
data "azurerm_storage_account" "log_sa_devops" {
  provider            = azurerm.devops
  name                = "salogcontnprod"
  resource_group_name = "rg-devops"
}

# Log Analytics Workspace
data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

