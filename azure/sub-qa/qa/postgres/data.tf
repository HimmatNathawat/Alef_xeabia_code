
# Data source to get the subnet fr PostgreSQL delegation
data "azurerm_subnet" "postgres_subnet" {
  name                 = "subnet-postgres"
  virtual_network_name = "vnet-qa"
  resource_group_name  = "rg-qa"
}

# Data source to get the VNet ID
data "azurerm_virtual_network" "main" {
  name                = "vnet-qa"
  resource_group_name = "rg-qa"
}

# Data source to get the PostgreSQL DNS zone from connectivity subscription
data "azurerm_private_dns_zone" "postgres_shared" {
  provider            = azurerm.connectivity
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = "rg-nprod" # DNS zone created in connectivity subscription
}

# Data source to get Key Vault
data "azurerm_key_vault" "qa_kv" {
  name                = "kv-alef-qa"
  resource_group_name = "rg-qa"
}

# Data source to get PostgreSQL admin password from Key Vault
data "azurerm_key_vault_secret" "postgres_admin_password" {
  name         = "postgres-admin-password"
  key_vault_id = data.azurerm_key_vault.qa_kv.id
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.connectivity
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}
