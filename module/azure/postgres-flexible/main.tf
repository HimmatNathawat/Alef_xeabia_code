# PostgreSQL Flexible Server Module
# This module creates a comprehensive Azure PostgreSQL Flexible Server with security features

# PostgreSQL Flexible Server Resource
resource "azurerm_postgresql_flexible_server" "this" {
  name                   = var.name
  resource_group_name    = var.resource_group_name
  location              = var.location
  
  version               = var.postgres_version
  
  create_mode           = var.create_mode
  source_server_id      = var.source_server_id
  
  administrator_login    = var.administrator_login
  administrator_password = var.administrator_password
  
  sku_name              = var.sku_name
  
  # Storage Configuration
  storage_mb            = var.storage_size_gb * 1024
  auto_grow_enabled     = var.auto_grow_enabled
  
  # Backup Configuration
  backup_retention_days        = var.backup_retention_days
  geo_redundant_backup_enabled = var.geo_redundant_backup_enabled
  
  # Network Configuration
  delegated_subnet_id           = var.delegated_subnet_id
  private_dns_zone_id          = var.private_dns_zone_id
  public_network_access_enabled = var.public_network_access_enabled
  zone = var.availability_zone
  # High Availability Configuration
  dynamic "high_availability" {
    for_each = var.high_availability_enabled ? [1] : []
    content {
      mode                      = var.high_availability_mode
      standby_availability_zone = var.high_availability_mode == "ZoneRedundant" ? var.standby_availability_zone : null
    }
  }
  
  # Maintenance Window
  maintenance_window {
    day_of_week  = var.maintenance_window.day_of_week
    start_hour   = var.maintenance_window.start_hour
    start_minute = var.maintenance_window.start_minute
  }
  
  # Authentication Configuration
  dynamic "authentication" {
    for_each = var.azure_ad_auth_enabled ? [1] : []
    content {
      active_directory_auth_enabled = true
    }
  }
  
  # User Assigned Managed Identity for Azure AD authentication
  dynamic "identity" {
    for_each = var.azure_ad_auth_enabled && var.user_assigned_identity_id != null ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = [var.user_assigned_identity_id]
    }
  }
  
  # Tags with automatic Created timestamp
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
  
  lifecycle {
    ignore_changes = [tags["Created"], create_mode]
  }
}

# Primary Azure AD Administrator (if Azure AD auth is enabled)
resource "azurerm_postgresql_flexible_server_active_directory_administrator" "primary" {
  count       = var.azure_ad_auth_enabled ? 1 : 0
  resource_group_name = var.resource_group_name
  server_name        = azurerm_postgresql_flexible_server.this.name
  principal_name     = var.azure_ad_administrator_login
  principal_type     = "User"
  object_id          = var.azure_ad_administrator_object_id
  tenant_id          = var.azure_ad_tenant_id
  
  depends_on = [azurerm_postgresql_flexible_server.this]
}

# PostgreSQL Configuration Parameters
resource "azurerm_postgresql_flexible_server_configuration" "this" {
  for_each = var.postgres_configurations
  
  name      = each.key
  server_id = azurerm_postgresql_flexible_server.this.id
  value     = each.value
}

# Firewall Rules
resource "azurerm_postgresql_flexible_server_firewall_rule" "this" {
  for_each = var.firewall_rules
  
  name             = each.key
  server_id        = azurerm_postgresql_flexible_server.this.id
  start_ip_address = each.value.start_ip_address
  end_ip_address   = each.value.end_ip_address
}

# Additional Azure AD Administrators
resource "azurerm_postgresql_flexible_server_active_directory_administrator" "additional" {
  for_each = var.azure_ad_auth_enabled ? var.additional_azure_ad_admins : {}
  
  resource_group_name = var.resource_group_name
  server_name        = azurerm_postgresql_flexible_server.this.name
  principal_name     = each.value.login
  principal_type     = "User"
  object_id          = each.value.object_id
  tenant_id          = each.value.tenant_id
  
  depends_on = [azurerm_postgresql_flexible_server.this]
}

# Azure AD authentication is now configurable via variables
