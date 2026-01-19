terraform {
  required_version = ">=0.13"
  required_providers {
    aiven = {
      source  = "aiven/aiven"
      version = ">= 3.8.0, < 5.0.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.0"
    }
  }
}



# Providers
provider "azurerm" {
  features {}
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
}

provider "azuread" {
  # Uses Azure CLI authentication
}


provider "aiven" {
  api_token = data.azurerm_key_vault_secret.aiven_api_key.value
}


