terraform {
  required_version = ">= 1.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Default provider (sub-conn-itops)
provider "azurerm" {
  features {}
  subscription_id = "64957eeb-4f72-4221-b879-27e3841ec817"  # sub-itops_connectivity
}

# Provider for sub-conn-itops (used for vnet-conn-itops-nprod)
provider "azurerm" {
  alias = "peer_conn_from_itops"
  subscription_id = "64957eeb-4f72-4221-b879-27e3841ec817"  # sub-itops_connectivity
  features {}
}

# Provider for sub-itops-nprod (used for vnet-itops-nprod)
provider "azurerm" {
  alias = "peer_conn_to_itops"
  subscription_id = "d896b220-ed30-443d-af6a-4ac1ae38e13f"  # sub-itops-nprod
  features {}
}

# Provider for sub-cx-prod (used for vnet-cx-nprod)
provider "azurerm" {
  alias           = "peer_cx_from_itops"
  subscription_id = "7416e0dc-8f6c-430b-a935-ea5287716689"  # sub-cx-nprod
  features {}
}

# Provider for sub-conn-itops (used for vnet-conn-itops-nprod and prod)
provider "azurerm" {
  alias = "sub_itops_conn"
  subscription_id = "64957eeb-4f72-4221-b879-27e3841ec817"  # sub-itops_connectivity
  features {}
}