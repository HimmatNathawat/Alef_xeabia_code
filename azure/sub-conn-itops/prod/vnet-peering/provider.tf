terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Default provider (sub-conn-itops-prod)
provider "azurerm" {
  features {}
  subscription_id = "64957eeb-4f72-4221-b879-27e3841ec817"  # sub-conn-itops-prod
}

# Provider for sub-conn-itops-prod (used for vnet-conn-itops-prod)
provider "azurerm" {
  alias = "peer_conn_from_itops"
  subscription_id = "64957eeb-4f72-4221-b879-27e3841ec817"  # sub-conn-itops-prod
  features {}
}

# Provider for sub-itops-prod (used for vnet-itops-prod)
provider "azurerm" {
  alias = "peer_conn_to_itops"
  subscription_id = "d896b220-ed30-443d-af6a-4ac1ae38e13f"  # sub-itops-prod
  features {}
}

# Provider for sub-cx-prod (used for vnet-cx-prod)
provider "azurerm" {
  alias           = "peer_cx_from_itops"
  subscription_id = "7416e0dc-8f6c-430b-a935-ea5287716689"  # sub-cx-prod
  features {}
}