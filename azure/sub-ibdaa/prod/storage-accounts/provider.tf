# Provider configuration for storage accounts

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
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  storage_use_azuread = true
  subscription_id     = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627" #sub-ibdaa-prod
}


# Hub subscription provider for cross-subscription DNS zones
provider "azurerm" {
  alias = "dns_prod"
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  storage_use_azuread = true
  subscription_id     = "f5e641ef-308f-4c55-b069-1a5b10733fc6" #  Hub subscription ID
}

# Connectivity subscription provider for monitoring resources (action groups)
provider "azurerm" {
  alias = "connectivity"
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  storage_use_azuread = true
  subscription_id     = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Connectivity subscription ID
}