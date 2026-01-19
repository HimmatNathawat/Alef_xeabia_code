# Backend configuration for consolidated mg-tech policies
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform"
   storage_account_name = "alefdevopsiacstatefiles"
    container_name       = "statefiles"
    key                  = "global/policy/mg-tech/mg-tech-consolidated-policies.tfstate"
    subscription_id      = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  }
}
