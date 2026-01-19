
# Get Azure subscription and tenant ID
data "azurerm_subscription" "current" {
  subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb"
}

# GCC Production Configuration Values
locals {
  gcc_cloud_name      = "azure-uae-north"
  gcc_network_cidrs   = ["10.151.2.0/24", "10.151.3.0/24"]
  gcc_subscription_id = "c36fdff5-3012-4e41-bf8a-373f8840e1eb"
  gcc_rg_name         = "rg-gcc"
  gcc_vnet_name       = "vnet-gcc"
  azure_tenant_id     = data.azurerm_subscription.current.tenant_id
}




# Fetch Aiven API token from Key Vault (using QA Key Vault)
data "azurerm_key_vault" "qa_kv" {
  provider            = azurerm.qa
  name                = "kv-alef-qa"
  resource_group_name = "rg-qa"
}

data "azurerm_key_vault_secret" "aiven_api_key" {
  provider     = azurerm.qa
  name         = "aiven-api-key"
  key_vault_id = data.azurerm_key_vault.qa_kv.id
}

# Get existing Azure resources
data "azurerm_resource_group" "gcc_rg" {
  name = local.gcc_rg_name
}

data "azurerm_virtual_network" "gcc_vnet" {
  name                = local.gcc_vnet_name
  resource_group_name = data.azurerm_resource_group.gcc_rg.name
}
#########################################################
# Azure AD App Registration and Service Principal for Aiven VNet Peering
#########################################################

# Create Azure AD Application Registration
# Note: sign_in_audience must be "AzureADMultipleOrgs" or "AzureADandPersonalMicrosoftAccount" for cross-tenant access
resource "azuread_application" "aiven_peering_app" {
  display_name = "aiven-gcc-vnet-peering"
  sign_in_audience = "AzureADMultipleOrgs"  # Changed to support multi-tenant authentication
  description  = "Service principal for Aiven VNet peering connections in GCC Production environment"
  api {
    requested_access_token_version = 2
  }
}

# Create Service Principal for the Application
resource "azuread_service_principal" "aiven_peering_sp" {
  client_id                    = azuread_application.aiven_peering_app.client_id
  description                  = "Service principal for Aiven VNet peering in GCC Production"
}

resource "azuread_application_password" "aiven_peering_sp_password" {
  application_id = azuread_application.aiven_peering_app.id
  display_name = "aiven-gcc-vnet-peering-password"
}


# Grant Network Contributor role to the service principal on the VNet
resource "azurerm_role_assignment" "aiven_peering_role" {
  role_definition_name             = "Network Contributor"
  principal_id                     = azuread_service_principal.aiven_peering_sp.object_id
  scope                            = data.azurerm_virtual_network.gcc_vnet.id
}

data "azuread_service_principal" "aiven_app_principal" {
  # Existing Aiven-managed app (do not recreate)
  client_id = "55f300d4-fc50-4c5e-9222-e90a6e2187fb"
}

resource "azurerm_role_definition" "aiven_peering_role" {
  name        = "aiven-gcc-peering-role"
  description = "Allows Aiven to create peering connections"
  scope       = "/subscriptions/${local.gcc_subscription_id}"

  permissions {
    actions = ["Microsoft.Network/virtualNetworks/peer/action"]
  }

  assignable_scopes = [
    "/subscriptions/${local.gcc_subscription_id}"
  ]

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_role_assignment" "aiven_service_role" {
  role_definition_id = azurerm_role_definition.aiven_peering_role.role_definition_resource_id
  principal_id       = data.azuread_service_principal.aiven_app_principal.object_id
  scope              = data.azurerm_virtual_network.gcc_vnet.id

  depends_on = [
    data.azuread_service_principal.aiven_app_principal,
    azurerm_role_assignment.aiven_peering_role
  ]
}

# Aiven Projects
data "aiven_project" "alef_gcc" {
  project = "alef-gcc"
}

data "aiven_project" "ccl_pg" {
  project = "ccl-pg"
}

# Aiven VPCs
resource "aiven_project_vpc" "alef_gcc_vpc" {
  project      = data.aiven_project.alef_gcc.project
  cloud_name   = local.gcc_cloud_name
  network_cidr = local.gcc_network_cidrs[0]

  timeouts {
    create = "30m"
  }
}

resource "aiven_project_vpc" "ccl_pg_vpc" {
  project      = data.aiven_project.ccl_pg.project
  cloud_name   = local.gcc_cloud_name
  network_cidr = local.gcc_network_cidrs[1]

  timeouts {
    create = "30m"
  }
}

# Aiven to Azure VPC Peering Connections
resource "aiven_azure_vpc_peering_connection" "alef_gcc_peering" {
  vpc_id                = aiven_project_vpc.alef_gcc_vpc.id
  peer_resource_group   = data.azurerm_resource_group.gcc_rg.name
  azure_subscription_id = local.gcc_subscription_id
  vnet_name             = data.azurerm_virtual_network.gcc_vnet.name
  peer_azure_app_id     = azuread_service_principal.aiven_peering_sp.client_id
  peer_azure_tenant_id   = local.azure_tenant_id

  depends_on = [
    azuread_service_principal.aiven_peering_sp,
    azurerm_role_assignment.aiven_peering_role
  ]
}

resource "aiven_azure_vpc_peering_connection" "ccl_pg_peering" {
  vpc_id                = aiven_project_vpc.ccl_pg_vpc.id
  peer_resource_group   = data.azurerm_resource_group.gcc_rg.name
  azure_subscription_id = local.gcc_subscription_id
  vnet_name             = data.azurerm_virtual_network.gcc_vnet.name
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
resource "azurerm_virtual_network_peering" "gcc_to_alef_gcc" {
  provider = azurerm.app
  name                         = "gcc-to-alef-gcc-aiven"
  remote_virtual_network_id    = aiven_azure_vpc_peering_connection.alef_gcc_peering.state_info["to-network-id"]
  resource_group_name          = data.azurerm_resource_group.gcc_rg.name
  virtual_network_name         = data.azurerm_virtual_network.gcc_vnet.name
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false

  depends_on = [
    aiven_azure_vpc_peering_connection.alef_gcc_peering
  ]
}

resource "azurerm_virtual_network_peering" "gcc_to_ccl_pg" {
  provider = azurerm.app
  name                         = "gcc-to-ccl-pg-aiven"
  remote_virtual_network_id    = aiven_azure_vpc_peering_connection.ccl_pg_peering.state_info["to-network-id"]
  resource_group_name          = data.azurerm_resource_group.gcc_rg.name
  virtual_network_name         = data.azurerm_virtual_network.gcc_vnet.name
  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
  allow_gateway_transit        = false
  use_remote_gateways          = false

  depends_on = [
    aiven_azure_vpc_peering_connection.ccl_pg_peering
  ]
}

