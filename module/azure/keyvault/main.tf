# Azure Key Vault Module
# This module creates a comprehensive Azure Key Vault with security features

# Key Vault Resource
resource "azurerm_key_vault" "this" {
  name                        = var.name
  location                    = var.location
  resource_group_name         = var.resource_group_name
  enabled_for_disk_encryption = var.enabled_for_disk_encryption
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  soft_delete_retention_days  = var.soft_delete_retention_days
  purge_protection_enabled    = var.purge_protection_enabled
  sku_name                    = var.sku_name
  public_network_access_enabled = var.public_network_access_enabled
  
    # Add lifecycle to handle timeouts and state issues
  lifecycle {
  ignore_changes = [
    tags["Created"],
    purge_protection_enabled
  ]
}

  # Network Access Control
  dynamic "network_acls" {
    for_each = var.network_acls != null ? [var.network_acls] : []
    content {
      default_action             = network_acls.value.default_action
      bypass                     = network_acls.value.bypass
      ip_rules                   = network_acls.value.ip_rules
      virtual_network_subnet_ids = network_acls.value.virtual_network_subnet_ids
    }
  }

  # Access Policies (if not using RBAC)
  dynamic "access_policy" {
    for_each = var.enable_rbac_authorization ? [] : var.access_policies
    content {
      tenant_id = access_policy.value.tenant_id
      object_id = access_policy.value.object_id

      key_permissions = access_policy.value.key_permissions
      secret_permissions = access_policy.value.secret_permissions
      certificate_permissions = access_policy.value.certificate_permissions
      storage_permissions = access_policy.value.storage_permissions
    }
  }

  # RBAC Authorization
  rbac_authorization_enabled = var.enable_rbac_authorization

  # Tags with automatic Created timestamp
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}

# Diagnostic Settings
resource "azurerm_monitor_diagnostic_setting" "keyvault" {
  count              = var.enable_diagnostic_settings && var.storage_account_id != "" ? 1 : 0
  name               = "${var.name}-diagnostics"
  target_resource_id = azurerm_key_vault.this.id
  storage_account_id = var.storage_account_id

  enabled_log {
    category = "AuditEvent"
  }

  enabled_log {
    category = "AzurePolicyEvaluationDetails"
  }

  lifecycle {
    create_before_destroy = true
  }
}

# RBAC Role Assignment for Key Vault Administrator (when using RBAC)
resource "azurerm_role_assignment" "keyvault_admin" {
  count                = var.enable_rbac_authorization && var.assign_admin_role ? 1 : 0
  scope                = azurerm_key_vault.this.id
  role_definition_name = "Key Vault Administrator"
  principal_id         = var.admin_principal_id
  
  depends_on = [azurerm_key_vault.this]

  lifecycle {
    ignore_changes = [
      principal_id
    ]
  }
}

# Private Endpoint for Key Vault (if enabled)
resource "azurerm_private_endpoint" "keyvault" {
  count               = var.enable_private_endpoint ? 1 : 0
  name                = "${var.name}-pe"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.private_endpoint_subnet_id

  private_service_connection {
    name                           = "${var.name}-psc"
    private_connection_resource_id = azurerm_key_vault.this.id
    is_manual_connection           = false
    subresource_names              = ["vault"]
  }

  private_dns_zone_group {
    name                 = "${var.name}-pdzg"
    private_dns_zone_ids = var.private_dns_zone_ids
  }

  # Tags with automatic Created timestamp
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    create_before_destroy = true
    ignore_changes = [tags["Created"]]
  }
}

# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}
