
# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}

# Data source to get the subnet for MySQL delegation
data "azurerm_subnet" "mysql_subnet" {
  name                 = "subnet-mysql"
  virtual_network_name = "vnet-qa"
  resource_group_name  = "rg-qa"
}

# when deployed with VNet injection (delegated subnet)

# Data source to get the VNet ID
data "azurerm_virtual_network" "main" {
  name                = "vnet-qa"
  resource_group_name = "rg-qa"
}

# Data source to get the MySQL DNS zone from connectivity subscription
data "azurerm_private_dns_zone" "mysql_shared" {
  provider            = azurerm.connectivity
  name                = "privatelink.mysql.database.azure.com"
  resource_group_name = "rg-nprod" # DNS zone created in connectivity subscription but in nprd resource group
}

# Data source to get Key Vault
data "azurerm_key_vault" "qa_kv" {
  name                = "kv-alef-qa"
  resource_group_name = "rg-qa"
}

# Data source to get MySQL admin password from Key Vault
data "azurerm_key_vault_secret" "mysql_admin_password" {
  name         = "mysql-admin-password"
  key_vault_id = data.azurerm_key_vault.qa_kv.id
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.sub_conn
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Data source for Log Analytics workspace (for diagnostics)
data "azurerm_log_analytics_workspace" "nprod_law" {
  provider            = azurerm.sub_conn
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

# Data source for storage account (for diagnostics)
data "azurerm_storage_account" "salogqa" {
  name                = "salogqa"
  resource_group_name = "rg-qa"
}