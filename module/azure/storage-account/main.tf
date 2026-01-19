# Storage Account Module
# Creates Azure Storage Account with containers

resource "azurerm_storage_account" "storage_account" {
  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type
  account_kind             = var.account_kind

  # Security settings
  allow_nested_items_to_be_public = var.allow_nested_items_to_be_public
  min_tls_version                 = var.min_tls_version
  shared_access_key_enabled       = var.shared_access_key_enabled

  # Network access
  public_network_access_enabled = var.public_network_access_enabled

  # Network rules for trusted Microsoft services - COMMENTED OUT DUE TO SERVICE ENDPOINT ISSUE
  # network_rules {
  #   default_action             = "Deny"
  #   bypass                     = ["AzureServices"]
  #   ip_rules                   = var.allowed_ip_rules
  #   virtual_network_subnet_ids = var.subnet_id != null ? [var.subnet_id] : var.allowed_subnet_ids
  # }

  # Blob properties
  blob_properties {
    versioning_enabled       = var.versioning_enabled
    change_feed_enabled      = var.change_feed_enabled
    change_feed_retention_in_days = var.change_feed_retention_days

    delete_retention_policy {
      days = var.delete_retention_days
    }

    container_delete_retention_policy {
      days = var.container_delete_retention_days
    }

    cors_rule {
      allowed_headers    = var.cors_allowed_headers
      allowed_methods    = var.cors_allowed_methods
      allowed_origins    = var.cors_allowed_origins
      exposed_headers    = var.cors_exposed_headers
      max_age_in_seconds = var.cors_max_age_in_seconds
    }
  }

  # SFTP configuration
  sftp_enabled = var.sftp_enabled

  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Static Website Configuration (using new resource instead of deprecated block)
resource "azurerm_storage_account_static_website" "static_website" {
  count = var.enable_static_website ? 1 : 0

  storage_account_id = azurerm_storage_account.storage_account.id

  index_document     = "index.html"
  error_404_document = "404.html"
}

# Create containers based on the provided list
resource "azurerm_storage_container" "containers" {
  for_each = toset(var.container_names)

  name                  = each.value
  storage_account_id    = azurerm_storage_account.storage_account.id
  container_access_type = var.container_access_type

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      container_access_type
    ]
  }
}

# Create a management policy for Cool access tier
resource "azurerm_storage_management_policy" "cool_tier_policy" {
  storage_account_id = azurerm_storage_account.storage_account.id

  rule {
    name    = "coolTierRule"
    enabled = true

    filters {
      blob_types = ["blockBlob"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 0
      }
    }
  }

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      rule
    ]
  }
}

# Private Endpoint for Storage Account
module "private_endpoint" {
  count  = var.create_private_endpoint ? 1 : 0
  source = "../private-endpoint"

  endpoints            = var.private_endpoints
  target_resource_id   = azurerm_storage_account.storage_account.id
  resource_group_name  = var.resource_group_name
  location             = var.location
  subnet_id            = var.subnet_id
  tags                 = var.tags
}

# Diagnostic Settings
resource "azurerm_monitor_diagnostic_setting" "storage_account" {
  count = var.enable_diagnostic_settings && var.storage_account_id_sa != null ? 1 : 0

  name               = var.diagnostic_setting_name != null ? var.diagnostic_setting_name : "${var.storage_account_name}-diagnostics"
  target_resource_id = azurerm_storage_account.storage_account.id
  storage_account_id = var.storage_account_id_sa

  # Metrics only - Log categories and category groups are not supported for storage accounts
  enabled_metric {
    category = "Capacity"
  }

  enabled_metric {
    category = "Transaction"
  }

  lifecycle {
    create_before_destroy = true
  }
}
