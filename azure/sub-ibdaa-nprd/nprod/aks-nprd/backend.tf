terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform"
    storage_account_name = "alefdevopsiacstatefiles"
    container_name       = "statefiles"
    key                  = "sub-ibdaa-nprd/nprod/rg-ibdaa-nprod/ibdaa-aks-nprd-01/ibdaa-aks-nprd-01.tfstate"
    subscription_id      = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  }
}
