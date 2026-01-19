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
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4" #sub-bigdata
}

provider "azurerm" {
  alias = "sub_conn"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # sub-conn
}

provider "azurerm" {
  alias = "sub_devops"
  features {}
  subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5" # sub-devops
}

provider "azurerm" {
  alias = "sub_nprd"
  features {}
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a" # sub-nprd
}
