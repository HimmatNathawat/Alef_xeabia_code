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
  subscription_id = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627" #sub-ibdaa-prd
}

# Provider for monitoring subscription (where Log Analytics workspace exists)
provider "azurerm" {
  alias = "connectivity"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" #sub-connectivity
}

provider "azurerm" {
  alias = "nprd"
  features {}
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a" #sub-nprd
}