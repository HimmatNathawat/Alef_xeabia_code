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
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
}

provider "azapi" {
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
}