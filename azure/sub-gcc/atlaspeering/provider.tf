# MongoDB Atlas VNet Peering Provider Configuration
# Based on: https://github.com/mongodb/terraform-provider-mongodbatlas/tree/v2.0.0/examples/mongodbatlas_network_peering/azure

# Provider Configuration
terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    mongodbatlas = {
      source  = "mongodb/mongodbatlas"
      version = ">= 1.1.1"
    }
  }
}

# Azure Provider Configuration
provider "azurerm" {
  features {}
  subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb"
}

provider "azurerm" {
  alias = "nprd"
  features {}
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
}

# Data source for Key Vault
data "azurerm_key_vault" "keyvault" {
  provider            = azurerm.nprd
  name                = "kv-nprod"
  resource_group_name = "rg-nprd"
}

# Data source for MongoDB Atlas API keys from Key Vault
data "azurerm_key_vault_secret" "mongodb_atlas_public_key" {
  provider     = azurerm.nprd
  name         = "atlas-pub-key"
  key_vault_id = data.azurerm_key_vault.keyvault.id
}

data "azurerm_key_vault_secret" "mongodb_atlas_private_key" {
  provider     = azurerm.nprd
  name         = "atlas-pri-key"
  key_vault_id = data.azurerm_key_vault.keyvault.id
}

# MongoDB Atlas Provider Configuration
provider "mongodbatlas" {
  public_key  = data.azurerm_key_vault_secret.mongodb_atlas_public_key.value
  private_key = data.azurerm_key_vault_secret.mongodb_atlas_private_key.value
}
