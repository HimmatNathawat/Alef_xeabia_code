
locals {
  tags = {
    Purpose     = "ibdaa-prod-secrets-management"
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

# Generate secure random password for mysql administrator
resource "random_password" "mysql_admin_password" {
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

resource "random_password" "acr_admin_password" {
  length  = 32
  special = true
  upper   = true
  lower   = true
  numeric = true

}

# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}

data "azurerm_resource_group" "rg_ibdaa_prod" {
  name = "rg-ibdaa-prod"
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

data "azurerm_virtual_network" "ibdaa_prod_vnet" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name
}

# Data source to get the subnet for private endpoint
data "azurerm_subnet" "pe_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.ibdaa_prod_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_prod.name
}

data "azurerm_storage_account" "diag" {
  name                = "salogibdaaprod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name

}

data "azurerm_private_dns_zone" "kv" {
  name                = "privatelink.vaultcore.azure.net"
  provider            = azurerm.global_shared
  resource_group_name = "rg-prod"
}
# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.global_shared
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Key Vault Module
# Note: Log Analytics workspace (law-prod) must be deployed first
module "keyvault" {
  source = "../../../../module/azure/keyvault"

  name                = "kv-ibdaa-prod"
  location            = data.azurerm_resource_group.rg_ibdaa_prod.location
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name

  # SKU Configuration
  sku_name = "standard" # standard or premium

  # Security Configuration
  soft_delete_retention_days  = 7
  purge_protection_enabled    = true # true for production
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
    virtual_network_subnet_ids = []
  }

  # Private Endpoint Configuration - Disabled (using separate PE module instead)
  enable_private_endpoint    = false
  private_endpoint_subnet_id = data.azurerm_subnet.pe_subnet.id
  private_dns_zone_ids       = [data.azurerm_private_dns_zone.kv.id]

  # Diagnostic Settings - Enabled with Log Analytics workspace
  enable_diagnostic_settings = true
  storage_account_id         = data.azurerm_storage_account.diag.id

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

resource "azurerm_key_vault_secret" "mysql_admin_password" {
  name         = "mysql-admin-password"
  value        = random_password.mysql_admin_password.result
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

resource "azurerm_key_vault_secret" "acr_admin_password" {
  name         = "acr-admin-password"
  value        = random_password.acr_admin_password.result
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

  rotation_policy {
    expire_after         = "P90D"
    notify_before_expiry = "P30D"

    automatic {
      time_after_creation = "P30D"
    }
  }
   lifecycle {
    prevent_destroy = true
    ignore_changes  = [
      expiration_date ]
  }

  depends_on = [module.keyvault]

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
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name
  location            = data.azurerm_resource_group.rg_ibdaa_prod.location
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

# RBAC Role for Disk Encryption Set to access Key Vault
resource "azurerm_role_assignment" "encryption-disk" {
  scope                = module.keyvault.key_vault_id
  role_definition_name = "Key Vault Crypto Service Encryption User"
  principal_id         = azurerm_disk_encryption_set.encryption_set.identity[0].principal_id
}
# RBAC Role for Current Admin/User
resource "azurerm_role_assignment" "kv_encryption_admin" {
  scope                = module.keyvault.key_vault_id
  role_definition_name = "Key Vault Administrator"
  principal_id         = data.azurerm_client_config.current.object_id
}

# Private Endpoint for Key Vault using reusable PE module
module "keyvault_private_endpoint" {
  source = "../../../../module/azure/private-endpoint"

  # Ensure Key Vault is created first
  depends_on = [module.keyvault]

  location            = "UAE North"
  resource_group_name = "rg-ibdaa-prod"
  subnet_id           = data.azurerm_subnet.pe_subnet.id
  target_resource_id  = module.keyvault.key_vault_id

  # Endpoints Configuration
  endpoints = {
    vault = {
      endpoint_name    = "pe-kv-ibdaa-prod"
      connection_name  = "keyvault-connection"
      subresource_name = "vault"

      dns_zone_group = {
        group_name  = "kv-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.kv.id
      }
    }
  }

  tags = merge(local.tags, {
    Component = "private-endpoint"
  })
}
