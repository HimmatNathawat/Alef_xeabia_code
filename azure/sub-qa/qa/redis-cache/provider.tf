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
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002" # sub-qa
}

provider "azurerm" {
  alias           = "dns_nprod"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Non-Prod subscription for DNS zones
}

provider "azurerm" {
  alias           = "sub_conn"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Monitoring subscription for action group
}