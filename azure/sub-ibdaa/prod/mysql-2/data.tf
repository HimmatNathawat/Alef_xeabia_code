
# Fetch existing Resource Group for Ibdaa Production
data "azurerm_resource_group" "rg_ibdaa_prod" {
  name = "rg-ibdaa-prod"
}

# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}

# Data source to get the subnet for MySQL delegation
data "azurerm_subnet" "mysql_subnet" {
  name                 = "subnet-mysql"
  virtual_network_name = "vnet-ibdaa-prod"
  resource_group_name  = "rg-ibdaa-prod"
}

# when deployed with VNet injection (delegated subnet)

# Data source to get the VNet ID
data "azurerm_virtual_network" "main" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = "rg-ibdaa-prod"
}

# Data source to get the MySQL DNS zone from connectivity subscription
data "azurerm_private_dns_zone" "mysql_shared" {
  provider            = azurerm.connectivity
  name                = "privatelink.mysql.database.azure.com"
  resource_group_name = "rg-prod" # DNS zone created in connectivity subscription but in nprd resource group
}

# Data source to get Key Vault
data "azurerm_key_vault" "ibdaa_prod_kv" {
  name                = "kv-ibdaa-prod"
  resource_group_name = "rg-ibdaa-prod"
}

# Data source to get MySQL admin password from Key Vault
data "azurerm_key_vault_secret" "mysql_admin_password" {
  name         = "mysql-admin-password"
  key_vault_id = data.azurerm_key_vault.ibdaa_prod_kv.id
}
# Data source to get Resource Group
data "azurerm_storage_account" "sa" {
  name                = "salogibdaaprod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.connectivity
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}