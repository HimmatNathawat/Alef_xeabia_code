terraform {
  required_version = ">=0.13"
  required_providers {
    aiven = {
      source  = "aiven/aiven"
      version = ">= 3.8.0, < 5.0.0"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~> 2.0"
    }
  }
}
# Alias provider using the local AAD application we create (used only if you need to act as that app)
# This provider authenticates as the service principal to create the peering connection
# auxiliary_tenant_ids includes the Aiven tenant for cross-tenant authentication
provider "azurerm" {
  features {}
  alias = "app"
  # Authenticate as the application we create below (client creds created by azuread_application_password)
  client_id = azuread_application.aiven_peering_app.client_id
  client_secret = azuread_application_password.aiven_peering_sp_password.value
  subscription_id = data.azurerm_subscription.current.subscription_id
  tenant_id = data.azurerm_subscription.current.tenant_id
  # Aiven tenant ID for cross-tenant peering authentication
  auxiliary_tenant_ids = ["8af71f19-4241-428e-be5f-26b7433a9a33"]
}


# Providers
provider "azurerm" {
  features {}
  subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb"
}

provider "azuread" {
  # Uses Azure CLI authentication
}

# Provider for QA subscription to access QA Key Vault
provider "azurerm" {
  alias           = "qa"
  features {}
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
}

provider "aiven" {
  api_token = data.azurerm_key_vault_secret.aiven_api_key.value
}


