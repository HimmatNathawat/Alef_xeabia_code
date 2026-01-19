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
  subscription_id = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627" #sub-ibdaa-prod
}

# Aliased provider for cross-subscription DNS (NPROD)
provider "azurerm" {
  alias = "dns_prod"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # your nprod subscription (update if needed)
}

provider "azurerm" {
  alias           = "connectivity"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Replace with actual Non-Prod subscription ID
  features {}
}