terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}
# Non-Prod DNS Provider Configuration

# Default provider (Hub subscription)
provider "azurerm" {
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Replace with actual Non-Prod subscription ID
}

# Hub subscription provider
provider "azurerm" {
  alias           = "dns_nprod"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # Replace with actual Non-Prod subscription ID
  features {}
}

# Spoke subscription provider
provider "azurerm" {
  alias           = "dns_nprd"
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a" # Spoke subscription ID
  features {}
}

# Bigdata subscription provider
provider "azurerm" {
  alias           = "sub_bigdata"
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4" #sub-bigdata
  features {}
}

provider "azurerm" {
  alias           = "sub_qa"
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002" #sub-qa
  features {}
}

provider "azurerm" {
  alias           = "sub_ibdaa-nonprod"
  subscription_id = "eaa32c54-9bc8-47ec-86ae-f402aa934494" #sub-ibdaa-nonprod
  features {}
}