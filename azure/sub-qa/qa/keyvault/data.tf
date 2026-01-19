
# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}

# Data source to get Log Analytics workspace ID
# Note: This workspace must be deployed first before Key Vault
data "azurerm_log_analytics_workspace" "nprod_law" {
  provider            = azurerm.sub_conn
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

# Data source to get the subnet for private endpoint
data "azurerm_subnet" "pe_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = "vnet-qa"
  resource_group_name  = "rg-qa"
}

data "azurerm_resource_group" "rg_qa" {
  name = "rg-qa"
}

data "azurerm_private_dns_zone" "kv" {
  name                = "privatelink.vaultcore.azure.net"
  provider = azurerm.sub_conn
  resource_group_name = "rg-prod"
}

data "azurerm_storage_account" "sa" {
  name                = "salogqa"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
}

 
# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.sub_conn
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Data source for Storage Account (for diagnostics)
data "azurerm_storage_account" "qasalogs" {
  name                = "qasalogs"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
}
