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
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
}

provider "azapi" {
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
}