terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Default provider for devops subscription
provider "azurerm" {
  features {
  }
  subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5" # sub-devops subscription ID
}

# Provider for connectivity subscription (for key vault access)
provider "azurerm" {
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Replace with actual connectivity subscription ID
  alias           = "connectivity"
}
