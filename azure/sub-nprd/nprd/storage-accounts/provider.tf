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
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"  # Replace with actual Hub subscription ID
}

# Spoke subscription provider
provider "azurerm" {
  alias = "dns_nprd"
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  storage_use_azuread = true
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
}

# Hub subscription provider for cross-subscription DNS zones
provider "azurerm" {
  alias = "dns_nprod"
  features {
    resource_group {
      prevent_deletion_if_contains_resources = false
    }
  }
  storage_use_azuread = true
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"  # Replace with actual Hub subscription ID
}
