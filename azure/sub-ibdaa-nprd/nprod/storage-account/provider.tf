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
      prevent_deletion_if_contains_resources = true
    }
  }
  subscription_id     = "eaa32c54-9bc8-47ec-86ae-f402aa934494" #sub-ibdaa-nprd
  storage_use_azuread = true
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
  subscription_id     = "f5e641ef-308f-4c55-b069-1a5b10733fc6" #  Hub subscription ID
}
