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
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"  # Replace with actual Hub subscription ID
}

# Hub subscription provider
provider "azurerm" {
  alias = "peer_nprod_to_nprd"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  features {}
}

provider "azurerm" {
  alias = "peer_nprod_to_itops"
  subscription_id = "d896b220-ed30-443d-af6a-4ac1ae38e13f"
  features {}
}

# Connectivity ITOPS subscription (non-prod) - used for conn-itops-nprod resources
provider "azurerm" {
  alias           = "peer_conn_from_itops"
  subscription_id = "64957eeb-4f72-4221-b879-27e3841ec817"
  features {}
}

provider "azurerm" {
  alias           = "peer_conn_to_itops"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  features {}
}

# Spoke subscription provider
provider "azurerm" {
  alias = "peer_nprd_to_nprod"
  subscription_id = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"
  features {}
}

# Spoke subscription provider (sub-bigdata)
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

# spoke subscription provider (sub-ibdaa-nprd)
provider "azurerm" {
  alias           = "sub_ibdaa_nprd"
  subscription_id = "eaa32c54-9bc8-47ec-86ae-f402aa934494" # sub-ibdaa-nprd
  features {}
}


# MOE non-prod subscription provider
provider "azurerm" {
  alias           = "peer_nprod_to_moe"
  subscription_id = "21768c19-ac14-4fd1-861a-577a3204287a" # sub-moe-nprd
  features {}
}

provider "azurerm" {
  alias           = "sub_cx"
  subscription_id = "7416e0dc-8f6c-430b-a935-ea5287716689" # sub-moe-nprd
  features {}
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