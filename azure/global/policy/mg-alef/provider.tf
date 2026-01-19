# Provider configuration for mg-alef policies
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Default provider - for policy assignments at management group level
# Uses connectivity subscription for authentication (same as backend)
provider "azurerm" {
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
}

