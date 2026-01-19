
# Alias provider using the local AAD application we create (used only if you need to act as that app)
provider "azurerm" {
features {}
alias = "app"
# authenticate as the application we create below (client creds created by azuread_application_password)
client_id = azuread_application.aiven_peering_app.application_id
client_secret = azuread_application_password.aiven_peering_sp_password.value
subscription_id = data.azurerm_subscription.current.subscription_id
tenant_id = data.azurerm_subscription.current.tenant_id
auxiliary_tenant_ids = [azuread_service_principal.aiven_app_principal.application_tenant_id]
}
# Get Azure subscription and tenant ID
data "azurerm_subscription" "current" {
  subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
}

# QA Configuration Values
locals {
  qa_cloud_name      = "azure-uae-north"
  qa_network_cidrs   = ["10.151.0.0/24", "10.151.1.0/24"]
  qa_subscription_id = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"
  qa_rg_name         = "rg-qa"
  qa_vnet_name       = "vnet-qa"
  azure_tenant_id    = data.azurerm_subscription.current.tenant_id
}




# Fetch Aiven API token from Key Vault
data "azurerm_key_vault" "qa_kv" {
  name                = "kv-alef-qa"
  resource_group_name = local.qa_rg_name
}

data "azurerm_key_vault_secret" "aiven_api_key" {
  name         = "aiven-api-key"
  key_vault_id = data.azurerm_key_vault.qa_kv.id
}

# Get existing Azure resources
data "azurerm_resource_group" "qa_rg" {
  name = local.qa_rg_name
}

data "azurerm_virtual_network" "qa_vnet" {
  name                = local.qa_vnet_name
  resource_group_name = data.azurerm_resource_group.qa_rg.name
}
#########################################################
# Azure AD App Registration and Service Principal for Aiven VNet Peering
#########################################################

# Create Azure AD Application Registration
resource "azuread_application" "aiven_peering_app" {
  display_name = "aiven-qa-vnet-peering"
  sign_in_audience = "AzureADandPersonalMicrosoftAccount"
  description  = "Service principal for Aiven VNet peering connections in QA environment"
  api {
    requested_access_token_version = 2
  }
}

# Create Service Principal for the Application
resource "azuread_service_principal" "aiven_peering_sp" {
  client_id                    = azuread_application.aiven_peering_app.client_id
  description                  = "Service principal for Aiven VNet peering in QA"
}

resource "azuread_application_password" "aiven_peering_sp_password" {
  application_id = azuread_application.aiven_peering_app.id
  display_name = "aiven-qa-vnet-peering-password"
}


# Grant Network Contributor role to the service principal on the VNet
resource "azurerm_role_assignment" "aiven_peering_role" {
  role_definition_name             = "Network Contributor"
  principal_id                     = azuread_service_principal.aiven_peering_sp.object_id
  scope                            = data.azurerm_virtual_network.qa_vnet.id
}

resource "azuread_service_principal" "aiven_app_principal" {
  client_id = "55f300d4-fc50-4c5e-9222-e90a6e2187fb"
}

resource "azurerm_role_definition" "aiven_peering_role" {
  name        = "aiven-qa-peering-role"
  description = "Allows Aiven to create peering connections"
  scope       = "/subscriptions/${local.qa_subscription_id}"

  permissions {
    actions = ["Microsoft.Network/virtualNetworks/peer/action"]
  }

  assignable_scopes = [
    "/subscriptions/${local.qa_subscription_id}"
  ]

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_role_assignment" "aiven_service_role" {
  role_definition_id = azurerm_role_definition.aiven_peering_role.role_definition_resource_id
  principal_id       = azuread_service_principal.aiven_app_principal.object_id
  scope              = data.azurerm_virtual_network.qa_vnet.id

  depends_on = [
    azuread_service_principal.aiven_app_principal,
    azurerm_role_assignment.aiven_peering_role
  ]
}

# Aiven Projects
data "aiven_project" "pg_qa" {
  project = "pg-qa"
}

data "aiven_project" "alef_qa" {
  project = "alef-qa"
}



# Aiven VPCs
resource "aiven_project_vpc" "pg_qa_vpc" {
  project      = data.aiven_project.pg_qa.project
  cloud_name   = local.qa_cloud_name
  network_cidr = local.qa_network_cidrs[0]

  timeouts {
    create = "30m"
  }
}

resource "aiven_project_vpc" "alef_qa_vpc" {
  project      = data.aiven_project.alef_qa.project
  cloud_name   = local.qa_cloud_name
  network_cidr = local.qa_network_cidrs[1]

  timeouts {
    create = "30m"
  }
}

# Aiven to Azure VPC Peering Connections
resource "aiven_azure_vpc_peering_connection" "pg_qa_peering" {
  vpc_id                = aiven_project_vpc.pg_qa_vpc.id
  peer_resource_group   = data.azurerm_resource_group.qa_rg.name
  azure_subscription_id = local.qa_subscription_id
  vnet_name             = data.azurerm_virtual_network.qa_vnet.name
  peer_azure_app_id     = azuread_service_principal.aiven_peering_sp.client_id
  peer_azure_tenant_id   = local.azure_tenant_id

  depends_on = [
    azuread_service_principal.aiven_peering_sp,
    azurerm_role_assignment.aiven_peering_role
  ]
}

resource "aiven_azure_vpc_peering_connection" "alef_qa_peering" {
  vpc_id                = aiven_project_vpc.alef_qa_vpc.id
  peer_resource_group   = data.azurerm_resource_group.qa_rg.name
  azure_subscription_id = local.qa_subscription_id
  vnet_name             = data.azurerm_virtual_network.qa_vnet.name
  peer_azure_app_id     = azuread_service_principal.aiven_peering_sp.client_id
  peer_azure_tenant_id   = local.azure_tenant_id

  depends_on = [
    azuread_service_principal.aiven_peering_sp,
    azurerm_role_assignment.aiven_peering_role
  ]
}

# Azure to Aiven VNet Peerings (completing the bidirectional connection)
# Note: These peerings complete the connection from Azure side
# The remote_virtual_network_id comes from Aiven's peering state info
resource "azurerm_virtual_network_peering" "qa_to_pg_qa" {
  provider = azurerm.app
  name                         = "qa-to-pg-qa-aiven"
  remote_virtual_network_id    = aiven_azure_vpc_peering_connection.pg_qa_peering.state_info["to-network-id"]
  resource_group_name          = data.azurerm_resource_group.qa_rg.name
  virtual_network_name         = data.azurerm_virtual_network.qa_vnet.name
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false

  depends_on = [
    aiven_azure_vpc_peering_connection.pg_qa_peering
  ]
}

resource "azurerm_virtual_network_peering" "qa_to_alef_qa" {
  provider = azurerm.app
  name                         = "qa-to-alef-qa-aiven"
  remote_virtual_network_id    = aiven_azure_vpc_peering_connection.alef_qa_peering.state_info["to-network-id"]
  resource_group_name          = data.azurerm_resource_group.qa_rg.name
  virtual_network_name         = data.azurerm_virtual_network.qa_vnet.name
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false

  depends_on = [
    aiven_azure_vpc_peering_connection.alef_qa_peering
  ]
}

