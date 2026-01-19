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
  subscription_id = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627"
}

provider "azapi" {
  subscription_id = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627"
}