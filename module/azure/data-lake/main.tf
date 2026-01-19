# Storage Account Module
# Creates Azure Storage Account with containers

resource "azurerm_storage_account" "storage_account" {
  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = var.account_tier
  account_replication_type = var.account_replication_type
  account_kind             = var.account_kind
  access_tier = var.access_tier
  # Security settings
  allow_nested_items_to_be_public = var.allow_nested_items_to_be_public
  min_tls_version                 = var.min_tls_version
  is_hns_enabled                  = var.is_hns_enabled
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
    versioning_enabled            = var.versioning_enabled
    change_feed_enabled           = var.change_feed_enabled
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

# Create containers based on the provided list
resource "azurerm_storage_container" "containers" {
  for_each = toset(var.container_names)

  name                  = each.value
  storage_account_id    = azurerm_storage_account.storage_account.id
  container_access_type = var.container_access_type



  lifecycle {
    prevent_destroy = true
  }
}

# Private Endpoint for Storage Account
module "private_endpoint" {
  count  = var.create_private_endpoint ? 1 : 0
  source = "../private-endpoint"

  endpoints           = var.private_endpoints
  target_resource_id  = azurerm_storage_account.storage_account.id
  resource_group_name = var.resource_group_name
  location            = var.location
  subnet_id           = var.subnet_id
  tags                = var.tags
}

# ------------------------------------------------------------
# Diagnostic Settings for Storage Account
# ------------------------------------------------------------
resource "azurerm_monitor_diagnostic_setting" "storage_diagnostics" {
  name              = "${azurerm_storage_account.storage_account.name}-diag"
  target_resource_id = azurerm_storage_account.storage_account.id

  storage_account_id = var.storage_account_id

  enabled_metric {
    category = "Transaction"
  }

  enabled_metric {
    category = "Capacity"
  }

  depends_on = [azurerm_storage_account.storage_account]
}