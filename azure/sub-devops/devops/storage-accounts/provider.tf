terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Default provider - sub-devops
provider "azurerm" {
  features {}
  subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5"
}

# Provider for global-shared (for private DNS zones)
provider "azurerm" {
  alias           = "global_shared"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
}


