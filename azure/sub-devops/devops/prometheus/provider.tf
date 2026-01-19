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
  subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5"
}

provider "azurerm" {
  alias = "nprd"
  features {
    resource_group {
      prevent_deletion_if_contains_resources = true
    }
  }
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
}
