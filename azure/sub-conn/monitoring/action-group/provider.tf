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
  # Subscription configuration
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" #sub-conn
}

# Secondary provider for Key Vault subscription
provider "azurerm" {
  alias           = "kv"
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a" #sub-nprd
  features {}
}