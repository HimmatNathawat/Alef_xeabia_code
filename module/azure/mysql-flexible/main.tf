# Azure MySQL Flexible Server Module
# This module creates a comprehensive MySQL Flexible Server with security features

# Note: User Assigned Managed Identity should be created externally and passed via variables

resource "azurerm_mysql_flexible_server" "this" {
  name                   = var.name
  resource_group_name    = var.resource_group_name
  location              = var.location
  
  # MySQL Configuration
  version               = var.mysql_version
  
  # Creation Mode Configuration
  create_mode           = var.create_mode
  source_server_id      = var.source_server_id
  
  # Administrator Configuration (required for Default mode, optional for others)
  administrator_login    = var.administrator_login
  administrator_password = var.administrator_password
  
  # SKU Configuration
  sku_name              = var.sku_name
  
  # Storage Configuration
  storage {
    size_gb           = var.storage_size_gb
    auto_grow_enabled = var.auto_grow_enabled
    io_scaling_enabled = var.io_scaling_enabled
    iops              = var.iops
  }
  
  # Backup Configuration
  backup_retention_days        = var.backup_retention_days
  geo_redundant_backup_enabled = var.geo_redundant_backup_enabled
  
  # Network Configuration
  delegated_subnet_id          = var.delegated_subnet_id
  private_dns_zone_id         = var.delegated_subnet_id != null ? (
    var.external_private_dns_zone_id != null ? var.external_private_dns_zone_id : azurerm_private_dns_zone.mysql[0].id
  ) : null
  
  # High Availability Configuration
  dynamic "high_availability" {
    for_each = var.high_availability_enabled ? [1] : []
    content {
      mode                      = "ZoneRedundant"
      standby_availability_zone = var.standby_availability_zone
    }
  }
  
  # Authentication Configuration
  dynamic "identity" {
    for_each = var.azure_ad_auth_enabled && var.user_assigned_identity_id != null ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = [var.user_assigned_identity_id]
    }
  }

  # Zone Configuration
  zone = var.availability_zone
  
  # Tags with automatic Created timestamp
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    create_before_destroy = true
    ignore_changes = [tags["Created"]]
  }
}

# Primary Azure AD Administrator (if Azure AD auth is enabled)
resource "azurerm_mysql_flexible_server_active_directory_administrator" "primary" {
  count       = var.azure_ad_auth_enabled ? 1 : 0
  server_id   = azurerm_mysql_flexible_server.this.id
  identity_id = var.azure_ad_auth_enabled && var.user_assigned_identity_id != null ? var.user_assigned_identity_id : null
  login       = var.azure_ad_admin_login
  object_id   = var.azure_ad_admin_object_id
  tenant_id   = var.azure_ad_admin_tenant_id
  
  depends_on = [azurerm_mysql_flexible_server.this]
}

# Additional Azure AD Administrators
resource "azurerm_mysql_flexible_server_active_directory_administrator" "additional" {
  for_each = var.azure_ad_auth_enabled ? var.additional_azure_ad_admins : {}
  
  server_id   = azurerm_mysql_flexible_server.this.id
  identity_id = var.azure_ad_auth_enabled && var.user_assigned_identity_id != null ? var.user_assigned_identity_id : null
  login       = each.value.login
  object_id   = each.value.object_id
  tenant_id   = each.value.tenant_id
  
  depends_on = [azurerm_mysql_flexible_server.this]
}

# Firewall Rules (if any)
resource "azurerm_mysql_flexible_server_firewall_rule" "this" {
  for_each         = var.firewall_rules
  name             = each.key
  resource_group_name = var.resource_group_name
  server_name        = azurerm_mysql_flexible_server.this.name
  start_ip_address = each.value.start_ip
  end_ip_address   = each.value.end_ip
}

# Database Configuration
resource "azurerm_mysql_flexible_server_configuration" "this" {
  for_each            = var.mysql_configurations
  name                = each.key
  resource_group_name = var.resource_group_name
  server_name        = azurerm_mysql_flexible_server.this.name
  value               = each.value
}

# Private DNS Zone for MySQL (only if external DNS zone not provided)
resource "azurerm_private_dns_zone" "mysql" {
  count               = var.delegated_subnet_id != null && var.external_private_dns_zone_id == null ? 1 : 0
  name                = "privatelink.mysql.database.azure.com"
  resource_group_name = var.resource_group_name
  
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
  
  lifecycle {
    ignore_changes = [tags["Created"]]
  }
}

# Link Private DNS Zone to VNet (only if creating our own DNS zone)
resource "azurerm_private_dns_zone_virtual_network_link" "mysql" {
  count                 = var.delegated_subnet_id != null && var.external_private_dns_zone_id == null ? 1 : 0
  name                  = "${var.name}-dns-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.mysql[0].name
  virtual_network_id    = var.virtual_network_id
  
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
  
  lifecycle {
    ignore_changes = [tags["Created"]]
  }
}

# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}

# Diagnostics for MySQL
resource "azurerm_monitor_diagnostic_setting" "mysql_diagnostics" {
  count                     = var.enable_mysql_diagnostics ? 1 : 0
  name                      = "mysql-diagnostics"
  target_resource_id        = azurerm_mysql_flexible_server.this.id
  storage_account_id = var.storage_account_id

  dynamic "enabled_log" {
    for_each = var.mysql_diagnostic_log_categories
    content {
      category = enabled_log.value
    }
  }

  dynamic "metric" {
    for_each = var.enable_mysql_metrics ? [1] : []
    content {
      category = "AllMetrics"
      enabled  = true
    }
  }

  depends_on = [
    azurerm_mysql_flexible_server.this
  ]
}