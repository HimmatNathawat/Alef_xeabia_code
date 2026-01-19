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
  subscription_id = "35b824e4-f61b-4258-8367-8f929e6a1ca4" # sub-shared
}

provider "azurerm" {
  alias       = "global_shared"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"  # Subscription where DDoS plan exists
} 
