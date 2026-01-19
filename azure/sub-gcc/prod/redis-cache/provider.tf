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
  subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb" #sub-gcc
}

# Provider for connectivity subscription (for action group access)
provider "azurerm" {
  alias = "connectivity"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Connectivity subscription
}

provider "azurerm" {
  alias = "dns_prod"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Prod subscription for DNS zones
}