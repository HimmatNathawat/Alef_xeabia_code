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

# Provider for monitoring subscription (where Log Analytics workspace exists)
provider "azurerm" {
  alias = "law_monitoring"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Monitoring subscription ID
}

provider "azurerm" {
  alias = "dns_prod"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Non-Prod subscription for DNS zones
}
provider "azurerm" {
  alias           = "sub_conn"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Monitoring subscription for action group
}