# Terraform Backend Configuration for Allowed Locations Policy
# This file references the shared backend configuration

terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform"
    storage_account_name = "alefdevopsiacstatefiles"
    container_name       = "statefiles"
    key                  = "global/policy/mg-non-prod/mg-non-prod-policies.tfstate"
    subscription_id      = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  }
}
