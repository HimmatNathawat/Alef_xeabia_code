#  Azure Provider Configuration for ACR Deployment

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
  subscription_id = "eaa32c54-9bc8-47ec-86ae-f402aa934494" #sub-ibdaa-nprod
}
provider "azurerm" {
  alias = "dns_nprod"
  features {}
  subscription_id = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
}
