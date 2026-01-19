terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    fabric = {
      source  = "microsoft/fabric"
      version = "1.6.0"
    }
  }
}

provider "azurerm" {
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4" #sub-bigdata
}

# Configure the Microsoft Fabric Terraform Provider
provider "fabric" {
  # Configuration options
}