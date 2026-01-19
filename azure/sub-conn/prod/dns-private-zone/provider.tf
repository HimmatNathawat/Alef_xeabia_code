terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# --------------------------
# Default provider (Hub subscription)
# --------------------------
provider "azurerm" {
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Prod
}

# --------------------------
# DNS Prod provider (same as hub)
# --------------------------
provider "azurerm" {
  alias           = "dns_prod"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  features {}
}

# --------------------------
# Sub Ibdaa Prod provider
# --------------------------
provider "azurerm" {
  alias           = "sub_ibdaa"
  subscription_id = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627" # sub-ibdaa-prod
  features {}
}

# --------------------------
# Sub GCC Prod provider
# --------------------------
provider "azurerm" {
  alias           = "sub_gcc"
  subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb" # sub-gcc-prod
  features {}
}

# --------------------------
# Sub qa Prod provider
# --------------------------
provider "azurerm" {
  alias           = "sub_qa"
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002" # sub-qa-prod
  features {}
}

provider "azurerm" {
  alias           = "sub_devops"
  subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5" # sub-devops-prod
  features {} 
}

provider "azurerm" {
  alias           = "sub_bigdata"
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4" # sub-bigdata-prod
  features {}
}
