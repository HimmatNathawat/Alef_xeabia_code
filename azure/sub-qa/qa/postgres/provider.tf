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
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"  # sub-qa
}

# Provider for connectivity subscription (for DNS zone access)
provider "azurerm" {
  alias           = "connectivity" # Connectivity subscription sub-conn
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"  # Connectivity subscription
}

# Provider for connectivity subscription to access action group
# provider "azurerm" {
#   alias           = "sub_conn"
#   features {}
#   subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"  # Update with actual subscription ID if different
# }