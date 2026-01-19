# Data sources for existing Azure resources
data "azurerm_resource_group" "rg" {
  name = "rg-qa"
}

data "azurerm_virtual_network" "vnet" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.rg.name
}

# Data source for Key Vault
data "azurerm_key_vault" "keyvault" {
  provider = azurerm.nprd
  name                = "kv-nprod"
  resource_group_name = "rg-nprd"
}

# Data source for MongoDB Atlas API keys from Key Vault
data "azurerm_key_vault_secret" "mongodb_atlas_public_key" {
  provider = azurerm.nprd
  name         = "atlas-pub-key"
  key_vault_id = data.azurerm_key_vault.keyvault.id
}

data "azurerm_key_vault_secret" "mongodb_atlas_private_key" {
  provider = azurerm.nprd
  name         = "atlas-pri-key"
  key_vault_id = data.azurerm_key_vault.keyvault.id
}
