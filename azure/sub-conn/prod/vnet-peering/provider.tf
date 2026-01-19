terraform {
  required_version = ">= 1.3"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # HUB - PROD
}

# Hub subscription provider
provider "azurerm" {
  alias           = "peer_prod_hub"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  features {}
}

# Spoke provider - GCC
provider "azurerm" {
  alias           = "sub_gcc_prod"
  subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb"
  features {}
}

# Spoke provider - IBDAA
provider "azurerm" {
  alias           = "sub_ibdaa_prod"
  subscription_id = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627"
  features {}
}

# Spoke subscription provider (sub-octopus_nlp)
provider "azurerm" {
  alias           = "sub_onlp"
  subscription_id = "5ab2eed3-4a2a-4497-bd5c-d7eb903874f6" # sub-octopus_nlp
  features {}
}

# Spoke provider - SHARED
provider "azurerm" {
  alias           = "sub_shared"
  subscription_id = "35b824e4-f61b-4258-8367-8f929e6a1ca4"
  features {}
}

# spoke subscription provider (sub-moe)
provider "azurerm" {
  alias           = "sub_moe"
  subscription_id = "21768c19-ac14-4fd1-861a-577a3204287a" # sub-moe-prod
  features {}
}

# ITOPS production subscription provider
provider "azurerm" {
  alias           = "peer_nprod_to_itops"
  subscription_id = "d896b220-ed30-443d-af6a-4ac1ae38e13f" # ITOPS subscription
  features {}
}

provider "azurerm" {
  alias           = "sub_cx"
  subscription_id = "7416e0dc-8f6c-430b-a935-ea5287716689" # sub-cx-prod
  features {}
}
provider "azurerm" {
  alias           = "sub_bg_prod"
  subscription_id = "2d6b8851-e7a8-4937-bd33-503e6f5e87a4" # bg-prod
  features {}
}
provider "azurerm" {
  alias           = "sub_devops"
  subscription_id = "89bafb76-08f8-44ca-9cee-423428abddd5" # sub-devops
  features {}
}

# Connectivity ITOPS subscription (prod) - for vnet-conn-itops-prod
provider "azurerm" {
  alias           = "sub_conn_itops_prod"
  subscription_id = "64957eeb-4f72-4221-b879-27e3841ec817"
  features {}
}

provider "azurerm" {
  alias           = "sub_connectivity"
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6" # sub-conectivity
  features {}
}

