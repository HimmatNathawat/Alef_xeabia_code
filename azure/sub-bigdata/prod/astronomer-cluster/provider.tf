terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    astro = {
      source  = "astronomer/astro"
      version = "~> 1.0"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4" #sub-bigdata
}

provider "astro" {
  organization_id = data.azurerm_key_vault_secret.organization_id.value
  token           = data.azurerm_key_vault_secret.astronomer_token.value
}
