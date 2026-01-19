terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.15.0"
    }
    azapi = {
      source  = "azure/azapi"
      version = ">= 1.13.0"
    }
  }

  required_version = ">= 1.5.0" # optional, specify your Terraform version
}



provider "azurerm" {
  features {}
  subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb"
}

provider "azapi" {
  subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb"
}