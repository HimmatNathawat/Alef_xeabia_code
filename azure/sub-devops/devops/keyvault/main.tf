locals {
  tags = {
    Purpose     = "devops-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# ACR admin password (non-prod) stored in Key Vault
resource "random_password" "acr_admin_password" {
  length  = 32
  special = true
  upper   = true
  lower   = true
  numeric = true
}

# Get current client configuration
data "azurerm_client_config" "current" {}

# Reference to existing resource group
data "azurerm_resource_group" "kv_rg" {
  name     = "rg-devops"
  provider = azurerm
}

data "azurerm_log_analytics_workspace" "nprod_law" {
  provider            = azurerm.connectivity
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

data "azurerm_storage_account" "sa" {
  name                = "salogdevops"
  resource_group_name = data.azurerm_resource_group.kv_rg.name
}

# Data source to get the subnet for private endpoint
data "azurerm_subnet" "pe_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = "vnet-devops"
  resource_group_name  = "rg-devops"
}
data "azurerm_private_dns_zone" "kv" {
  name                = "privatelink.vaultcore.azure.net"
  provider = azurerm.connectivity
  resource_group_name = "rg-prod"
}


module "devops_keyvault" {
  source = "../../../../module/azure/keyvault"

  name                = "kv-alef-devops"
  location            = "UAE North"
  resource_group_name = data.azurerm_resource_group.kv_rg.name

  # SKU Configuration
  sku_name = "standard"  # standard or premium

  # Security Configuration
  soft_delete_retention_days = 7
  purge_protection_enabled   = false  # true for production

  # Access Control - Keep RBAC (cannot change permission model after creation)
  enable_rbac_authorization = true

  # Access Policies - Disabled when using RBAC
  access_policies = []

  # Network Access - Initially public, change to "Deny" after PE is deployed and tested
  network_acls = {
    default_action = "Deny"  # TODO: Change to "Deny" after PE is working
    bypass         = "AzureServices"
    ip_rules       = []
    virtual_network_subnet_ids = []
  }

  public_network_access_enabled = false

  # Private Endpoint Configuration - Disabled (using separate PE module instead)
  enable_private_endpoint = false
  private_endpoint_subnet_id = data.azurerm_subnet.pe_subnet.id
  private_dns_zone_ids = [data.azurerm_private_dns_zone.kv.id]

   # Diagnostic Settings - Enabled with Log Analytics workspace
  enable_diagnostic_settings = true
  storage_account_id         = data.azurerm_storage_account.sa.id

  # RBAC Configuration
  assign_admin_role    = true
  admin_principal_id   = data.azurerm_client_config.current.object_id


  # Tags
  tags = local.tags
}

# Store ACR admin password (non-prod) in Key Vault
resource "azurerm_key_vault_secret" "acr_admin_password" {
  name         = "acr-admin-password-nprd"
  value        = random_password.acr_admin_password.result
  key_vault_id = module.devops_keyvault.key_vault_id

  depends_on = [module.devops_keyvault]

  tags = local.tags
}

# Private Endpoint for Key Vault using reusable PE module
module "keyvault_private_endpoint" {
 source = "../../../../module/azure/private-endpoint"

# Ensure Key Vault is created first
depends_on = [module.devops_keyvault]

location            = "UAE North"
resource_group_name = "rg-devops"
subnet_id           = data.azurerm_subnet.pe_subnet.id
target_resource_id  = module.devops_keyvault.key_vault_id

# Endpoints Configuration
 endpoints = {
    vault = {
      endpoint_name    = "pe-kv-devops"
      connection_name  = "keyvault-connection"
      subresource_name = "vault"

      dns_zone_group = {
        group_name = "kv-dns-zone-group"
        dns_zone_id  = data.azurerm_private_dns_zone.kv.id
      }
    }
  }

  tags = merge(local.tags, {
    Component = "private-endpoint"
  })
}
