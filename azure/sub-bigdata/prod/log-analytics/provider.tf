terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4" #sub-bigdata
}

provider "azurerm" {
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # conn subscription
  alias           = "sub_connectivity"
}
