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
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4"
}

provider "azapi" {
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4"
}