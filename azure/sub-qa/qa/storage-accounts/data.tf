data "azurerm_resource_group" "rg_qa" {
  name = "rg-qa"
}

# Data source for QA virtual network
data "azurerm_virtual_network" "qa_vnet" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
}

# Data source for QA subnet
data "azurerm_subnet" "qa_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.qa_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_qa.name
}

# Cross-subscription data sources for NPROD Hub DNS zones
data "azurerm_private_dns_zone" "qa_hub_blob_zone" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.global_shared
}

data "azurerm_private_dns_zone" "qa_hub_file_zone" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.global_shared
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.sub_conn
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}