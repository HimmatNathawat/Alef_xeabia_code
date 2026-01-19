terraform {
  required_version = "~> 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }

  }
}

# Configure the Microsoft Azure Provider
provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
    key_vault {
      purge_soft_delete_on_destroy    = true
      recover_soft_deleted_key_vaults = true
    }
  }
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
}

provider "azurerm" {
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # conn subscription
  alias           = "connectivity"
}
