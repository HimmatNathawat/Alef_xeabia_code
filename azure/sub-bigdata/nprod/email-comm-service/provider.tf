terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azapi = {
      source  = "azure/azapi"
      version = ">= 1.13.0"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }

  storage_use_azuread = true
  subscription_id     = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4" # sub-bigdata
}

provider "azapi" {
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4" # sub-bigdata
}

