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
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
}

provider "azurerm" {
  alias = "peer_ina_to_idn"
  features {}
  subscription_id = "f6a75c5b-d9c7-474f-9e83-a8c61d180862"  # sub-ina
}
provider "azurerm" {
  alias = "peer_idn_to_ina"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"  # sub-conn
}

provider "azurerm" {
  alias           = "sub_connectivity"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # sub-conectivity
  features {}
}

provider "azurerm" {
  alias           = "sub_devops"
  subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5" # sub-devops
  features {}
}