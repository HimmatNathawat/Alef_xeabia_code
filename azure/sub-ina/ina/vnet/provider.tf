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
  subscription_id = "f6a75c5b-d9c7-474f-9e83-a8c61d180862"
} 
provider "azurerm" {
  alias           = "global_shared"
  features        {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
} 