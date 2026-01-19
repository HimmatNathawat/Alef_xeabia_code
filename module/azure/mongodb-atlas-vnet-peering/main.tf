# MongoDB Atlas VNet Peering Module
# Based on: https://github.com/mongodb/terraform-provider-mongodbatlas/tree/v2.0.0/examples/mongodbatlas_network_peering/azure

terraform {
  required_providers {
    mongodbatlas = {
      source  = "mongodb/mongodbatlas"
      version = ">= 1.1.1"
    }
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0"
    }
  }
}

# Data source for existing MongoDB Atlas Project
data "mongodbatlas_project" "atlas_project" {
  name = var.atlas_project_name
}

# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}

# Service Principal for MongoDB Atlas VNet Peering
# Based on: https://github.com/mongodb/terraform-provider-mongodbatlas/blob/v2.0.0/examples/mongodbatlas_network_peering/azure/atlas.tf

resource "azuread_service_principal" "atlas_sp" {
  count          = var.create_service_principal ? 1 : 0
  client_id      = var.application_id
}

data "azuread_service_principal" "atlas_sp" {
  count     = var.create_service_principal ? 0 : 1
  client_id = var.application_id
}

locals {
  atlas_sp_object_id = var.create_service_principal ? azuread_service_principal.atlas_sp[0].object_id : data.azuread_service_principal.atlas_sp[0].object_id
}

# Custom Role Definition for MongoDB Atlas VNet Peering (Official Documentation)
# NOTE: Custom role definition already exists in Azure. 
# If you need to manage it via Terraform, import it first:
# terraform import azurerm_role_definition.atlas_vnet_peering_role "/subscriptions/<SUBSCRIPTION_ID>/providers/Microsoft.Authorization/roleDefinitions/<ROLE_DEFINITION_ID>"
resource "azurerm_role_definition" "atlas_vnet_peering_role" {
  name  = "MongoDB-Atlas-VNet-Peering-Role-${replace(var.atlas_project_name, " ", "-")}"
  scope = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${var.azure_resource_group_name}/providers/Microsoft.Network/virtualNetworks/${var.azure_vnet_name}"

  permissions {
    actions = [
      "Microsoft.Network/virtualNetworks/virtualNetworkPeerings/read",
      "Microsoft.Network/virtualNetworks/virtualNetworkPeerings/write",
      "Microsoft.Network/virtualNetworks/virtualNetworkPeerings/delete",
      "Microsoft.Network/virtualNetworks/peer/action"
    ]
    not_actions = []
  }

  assignable_scopes = [
    "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${var.azure_resource_group_name}/providers/Microsoft.Network/virtualNetworks/${var.azure_vnet_name}",
  ]
}

# Role Assignment for MongoDB Atlas Service Principal
# NOTE: Role assignment already exists in Azure.
# If you need to manage it via Terraform, import it first:
# terraform import azurerm_role_assignment.atlas_sp_vnet_peering "/subscriptions/<SUBSCRIPTION_ID>/resourceGroups/<RG_NAME>/providers/Microsoft.Network/virtualNetworks/<VNET_NAME>|<PRINCIPAL_ID>|<ROLE_DEFINITION_ID>"
resource "azurerm_role_assignment" "atlas_sp_vnet_peering" {
  scope              = "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${var.azure_resource_group_name}/providers/Microsoft.Network/virtualNetworks/${var.azure_vnet_name}"
  role_definition_id = azurerm_role_definition.atlas_vnet_peering_role.role_definition_resource_id
  principal_id       = local.atlas_sp_object_id
}
resource "mongodbatlas_network_container" "network_container" {
  count = var.create_network_container ? 1 : 0
  project_id       = data.mongodbatlas_project.atlas_project.id
  atlas_cidr_block = var.atlas_cidr_block
  provider_name    = "AZURE"
  region           = "UAE_NORTH"
}

# MongoDB Atlas Network Peering
resource "mongodbatlas_network_peering" "atlas_peering" {
  project_id               = data.mongodbatlas_project.atlas_project.id
  container_id             = var.create_network_container ? mongodbatlas_network_container.network_container[0].id : var.atlas_container_id
  provider_name            = "AZURE"
  azure_directory_id       = var.azure_tenant_id
  azure_subscription_id    = var.azure_subscription_id
  resource_group_name      = var.azure_resource_group_name
  vnet_name                = var.azure_vnet_name
  atlas_cidr_block         = var.atlas_cidr_block
}

# Note: Azure VNet peering and service principal are not needed for MongoDB Atlas VNet peering
# The MongoDB Atlas side handles the peering connection automatically
