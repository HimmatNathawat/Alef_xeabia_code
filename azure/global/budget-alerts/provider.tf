terraform {
  required_version = ">= 1.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azapi = {
      source  = "azure/azapi"
      version = ">= 1.13.0"
    }
  }
  
}

# Default provider
provider "azurerm" {
  features {}
  resource_provider_registrations = "none"
}

# Provider aliases for each subscription
provider "azurerm" {
  alias           = "sub_nprd"
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_bi"
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_cx"
  subscription_id = "7416e0dc-8f6c-430b-a935-ea5287716689"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_devops"
  subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_dr"
  subscription_id = "6f7be716-6349-4013-b5db-1915624a561a"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_gcc"
  subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_ibdaa"
  subscription_id = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_ibdaa_nonprod"
  subscription_id = "eaa32c54-9bc8-47ec-86ae-f402aa934494"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_ina"
  subscription_id = "f6a75c5b-d9c7-474f-9e83-a8c61d180862"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_it_operations"
  subscription_id = "d896b220-ed30-443d-af6a-4ac1ae38e13f"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_marketplace"
  subscription_id = "c67da205-db31-403a-b393-86c84483f6a5"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_moe"
  subscription_id = "21768c19-ac14-4fd1-861a-577a3204287a"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_octopus_nlp"
  subscription_id = "5ab2eed3-4a2a-4497-bd5c-d7eb903874f6"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_poc"
  subscription_id = "5f76f344-ddad-4557-9bb3-0a2a729fcdb0"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_qa"
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
  features {}
  resource_provider_registrations = "none"
}

provider "azurerm" {
  alias           = "sub_shared"
  subscription_id = "35b824e4-f61b-4258-8367-8f929e6a1ca4"
  features {}
  resource_provider_registrations = "none"
}
