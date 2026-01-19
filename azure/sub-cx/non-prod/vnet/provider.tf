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
  subscription_id = "7416e0dc-8f6c-430b-a935-ea5287716689"
}

provider "azurerm" {
  alias = "global_shared"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Subscription where global resources exist
}