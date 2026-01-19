terraform {
  backend "azurerm" {
    #Backend configuration will be provided during terraform init
    # Example configuration for nested directory structure:
    resource_group_name   = "rg-terraform"
    storage_account_name  = "alefdevopsiacstatefiles"
    container_name        = "statefiles"
    key                   = "sub-conn/global-shared/frontdoor/prod-frontdoor.tfstate"
    subscription_id       = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  }
}
