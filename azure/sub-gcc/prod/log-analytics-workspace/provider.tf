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
  subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb"
}

provider "azurerm" {
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # conn subscription
  alias           = "sub_connectivity"
}
