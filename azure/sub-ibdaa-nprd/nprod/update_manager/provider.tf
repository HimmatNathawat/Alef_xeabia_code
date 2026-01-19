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
  subscription_id = "eaa32c54-9bc8-47ec-86ae-f402aa934494"
}

provider "azapi" {
  subscription_id = "eaa32c54-9bc8-47ec-86ae-f402aa934494"
}