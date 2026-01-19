terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform"
    storage_account_name = "alefdevopsiacstatefiles"
    container_name       = "statefiles"
    key                  = "sub-bigdata/prod/rg-bg-prod/splunk-connector-web-app/splunk-connector-web-app.tfstate"
    subscription_id      = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  }
}