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
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"  
}
provider "azurerm" {
  alias = "nprd"
  features {}
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
}

# MongoDB Atlas Provider Configuration
provider "mongodbatlas" {
  public_key  = data.azurerm_key_vault_secret.mongodb_atlas_public_key.value
  private_key = data.azurerm_key_vault_secret.mongodb_atlas_private_key.value
}
