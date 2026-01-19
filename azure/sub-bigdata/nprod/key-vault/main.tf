
locals {
  tags = {
    Purpose     = "bigdata-nprd-secrets-management"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "key-vault"
    ModifiedBy  = "OpenTofu"
  }
}

# Generate secure random password for PostgreSQL administrator
resource "random_password" "postgres_admin_password" {
  length  = 32
  special = true
  upper   = true
  lower   = true
  numeric = true
}

resource "random_password" "vm_admin_password" {
  length  = 32
  special = true
  upper   = true
  lower   = true
  numeric = true
}

# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "rg_nprd" {
  name = "rg-bg-nprod"
}

data "azurerm_resource_group" "rg_monitoring" {
  provider = azurerm.global_shared
  name     = "rg-monitoring"
}

data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

data "azurerm_virtual_network" "nprd_vnet" {
  name                = "vnet-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

# Data source to get the subnet for private endpoint
data "azurerm_subnet" "pe_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
}

# Storage account to receive diagnostics (salogbgnprod)
data "azurerm_storage_account" "salog" {
  name                = "salogbgnprod"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

data "azurerm_private_dns_zone" "kv" {
  name                = "privatelink.vaultcore.azure.net"
  provider = azurerm.global_shared
  resource_group_name = "rg-nprod"
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.global_shared
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Key Vault Module
# Note: Log Analytics workspace (law-nprod) must be deployed first
module "keyvault" {
  source = "../../../../module/azure/keyvault"

  name                = "kv-bg-nprod"
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name

  # SKU Configuration
  sku_name = "standard" # standard or premium

  # Security Configuration
  soft_delete_retention_days  = 7
  purge_protection_enabled    = false # true for production
  enabled_for_disk_encryption = true

  # Access Control - Keep RBAC (cannot change permission model after creation)
  enable_rbac_authorization = true

  # Access Policies - Disabled when using RBAC
  access_policies = []

  # Network Access - Initially public, change to "Deny" after PE is deployed and tested
  network_acls = {
    default_action             = "Deny" # TODO: Change to "Deny" after PE is working
    bypass                     = "AzureServices"
    ip_rules                   = []
    virtual_network_subnet_ids = [] # Allow only PE subnet
  }

   public_network_access_enabled = false

  # Private Endpoint Configuration - Disabled (using separate PE module instead)
  enable_private_endpoint    = false
  private_endpoint_subnet_id = data.azurerm_subnet.pe_subnet.id
  private_dns_zone_ids       = [data.azurerm_private_dns_zone.kv.id]

  # Diagnostic Settings - Enabled with Log Analytics workspace
  enable_diagnostic_settings = true
  storage_account_id = data.azurerm_storage_account.salog.id

  # RBAC Configuration
  assign_admin_role  = true
  admin_principal_id = data.azurerm_client_config.current.object_id

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id
 
  alerts = {
    api_usage_high = { enabled = true, threshold = 1000, severity = 2 }
    latency_high   = { enabled = true, threshold = 500, severity = 2 }
  }
 


  # Tags
  tags = local.tags
}

resource "azurerm_key_vault_secret" "postgres_admin_password" {
  name         = "postgres-admin-password"
  value        = random_password.postgres_admin_password.result
  key_vault_id = module.keyvault.key_vault_id

  depends_on = [module.keyvault]

  tags = local.tags
}

resource "azurerm_key_vault_secret" "vm_admin_password" {
  name         = "vm-admin-password"
  value        = random_password.vm_admin_password.result
  key_vault_id = module.keyvault.key_vault_id

  depends_on = [module.keyvault]

  tags = local.tags
}

# Key Vault Key for Encryption
resource "azurerm_key_vault_key" "encryption_key" {
  name         = "des-encryption-key"
  key_vault_id = module.keyvault.key_vault_id
  key_type     = "RSA"
  key_size     = 2048

  depends_on = [
    azurerm_key_vault_access_policy.encryption-user
  ]
  lifecycle {
      prevent_destroy = true
      ignore_changes = [
      expiration_date,
      rotation_policy,
      tags["Created"],
    ]
  }

  key_opts = [
    "decrypt",
    "encrypt",
    "sign",
    "unwrapKey",
    "verify",
    "wrapKey",
  ]
}

resource "azurerm_disk_encryption_set" "encryption_set" {
  name                = "des"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  location            = data.azurerm_resource_group.rg_nprd.location
  key_vault_key_id    = azurerm_key_vault_key.encryption_key.id

  identity {
    type = "SystemAssigned"
  }
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

resource "azurerm_key_vault_access_policy" "encryption-disk" {
  key_vault_id = module.keyvault.key_vault_id

  tenant_id = azurerm_disk_encryption_set.encryption_set.identity[0].tenant_id
  object_id = azurerm_disk_encryption_set.encryption_set.identity[0].principal_id

  key_permissions = [
    "Create",
    "Delete",
    "Get",
    "Purge",
    "Recover",
    "Update",
    "List",
    "Decrypt",
    "Sign",
  ]
}

resource "azurerm_key_vault_access_policy" "encryption-user" {
  key_vault_id = module.keyvault.key_vault_id

  tenant_id = data.azurerm_client_config.current.tenant_id
  object_id = data.azurerm_client_config.current.object_id

  key_permissions = [
    "Create",
    "Delete",
    "Get",
    "Purge",
    "Recover",
    "Update",
    "List",
    "Decrypt",
    "Sign",
    "GetRotationPolicy",
  ]
}

resource "azurerm_role_assignment" "encryption-disk" {
  scope                = module.keyvault.key_vault_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_disk_encryption_set.encryption_set.identity[0].principal_id
}
# Private Endpoint for Key Vault using reusable PE module
module "keyvault_private_endpoint" {
 source = "../../../../module/azure/private-endpoint"

# Ensure Key Vault is created first
depends_on = [module.keyvault]

location            = "UAE North"
resource_group_name = "rg-bg-nprod"
subnet_id           = data.azurerm_subnet.pe_subnet.id
target_resource_id  = module.keyvault.key_vault_id

# Endpoints Configuration
 endpoints = {
    vault = {
      endpoint_name    = "pe-kv-bg-nprod"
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
