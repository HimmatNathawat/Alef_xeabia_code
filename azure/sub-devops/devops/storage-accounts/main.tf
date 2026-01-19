# Common tags for DevOps storage accounts
locals {
  tags = {
    Purpose     = "flow-logs-storage"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "DevOps"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Low"
    ModifiedBy  = "OpenTofu"
  }
}

# Storage Account for NPROD Flow Logs (vnet-nprod in sub-conn)
module "salogcontnprod" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "salogcontnprod"
  resource_group_name      = data.azurerm_resource_group.rg_devops.name
  location                 = data.azurerm_resource_group.rg_devops.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  sftp_enabled                    = false
  shared_access_key_enabled       = true  # Required for flow logs

  # CORS Configuration
  cors_allowed_headers    = ["*"]
  cors_allowed_methods    = ["DELETE", "GET", "HEAD", "MERGE", "POST", "OPTIONS", "PUT"]
  cors_allowed_origins    = ["*"]
  cors_exposed_headers    = ["*"]
  cors_max_age_in_seconds = 200

  # Blob Configuration
  versioning_enabled              = true
  change_feed_enabled             = true
  change_feed_retention_days      = 30
  delete_retention_days           = 30
  container_delete_retention_days = 7
  container_access_type           = "private"

  # Log-related containers
  container_names = [
    "vnet-conn-nprod-flow-logs"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.devops_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-salogcontnprod-blob"
      connection_name  = "pe-salogcontnprod-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "salogcontnprod-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.devops_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-salogcontnprod-file"
      connection_name  = "pe-salogcontnprod-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "salogcontnprod-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.devops_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "NPROD Flow Logs Storage"
    BIA     = "Low"
  })
}

# Storage Account for PROD Flow Logs (vnet-prod in sub-conn)
module "salogcontprod" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "salogcontprod"
  resource_group_name      = data.azurerm_resource_group.rg_devops.name
  location                 = data.azurerm_resource_group.rg_devops.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  sftp_enabled                    = false
  shared_access_key_enabled       = true  # Required for flow logs

  # CORS Configuration
  cors_allowed_headers    = ["*"]
  cors_allowed_methods    = ["DELETE", "GET", "HEAD", "MERGE", "POST", "OPTIONS", "PUT"]
  cors_allowed_origins    = ["*"]
  cors_exposed_headers    = ["*"]
  cors_max_age_in_seconds = 200

  # Blob Configuration
  versioning_enabled              = true
  change_feed_enabled             = true
  change_feed_retention_days      = 30
  delete_retention_days           = 30
  container_delete_retention_days = 7
  container_access_type           = "private"

  # Log-related containers
  container_names = [
    "vnet-conn-prod-flow-logs"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.devops_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-salogcontprod-blob"
      connection_name  = "pe-salogcontprod-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "salogcontprod-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.devops_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-salogcontprod-file"
      connection_name  = "pe-salogcontprod-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "salogcontprod-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.devops_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "PROD Flow Logs Storage"
    BIA     = "Low"
  })
}

