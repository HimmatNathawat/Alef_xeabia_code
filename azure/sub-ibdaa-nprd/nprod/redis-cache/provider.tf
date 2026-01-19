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
  subscription_id = "eaa32c54-9bc8-47ec-86ae-f402aa934494" #sub-ibdaa-nprod
}

# Provider for monitoring subscription (where Log Analytics workspace exists)
provider "azurerm" {
  alias = "law_monitoring"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Monitoring subscription ID
}

provider "azurerm" {
  alias = "dns_nprod"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Non-Prod subscription for DNS zones
}