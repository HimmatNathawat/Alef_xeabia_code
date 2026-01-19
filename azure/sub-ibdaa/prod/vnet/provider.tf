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
  subscription_id = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627" #sub-ibdaa-prod
}

provider "azurerm" {
  alias       = "global_shared"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"  # Subscription where DDoS plan exists
}

# Provider for accessing monitoring resources (action groups)
provider "azurerm" {
  alias           = "sub_conn"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
} 
