# Common tags
locals {
  tags = {
    Purpose     = "bigdata nprd storage account to save vnet logs"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# Data source for NPRD resource group
data "azurerm_resource_group" "nprd_rg" {
  name = "rg-bg-nprod"
}

# Data source for NPRD virtual network
data "azurerm_virtual_network" "nprd_vnet" {
  name                = "vnet-bg-nprod"
  resource_group_name = data.azurerm_resource_group.nprd_rg.name
}

# Data source for NPRD subnet
data "azurerm_subnet" "nprd_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.nprd_rg.name
}

# Cross-subscription data sources for NPROD Hub DNS zones
data "azurerm_private_dns_zone" "nprod_hub_blob_zone" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.global_shared
}

data "azurerm_private_dns_zone" "nprod_hub_file_zone" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.global_shared
}

# NPROD Log Storage Account (salogbgnprod)
module "salogbgnprod" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "salogbgnprod"
  resource_group_name      = data.azurerm_resource_group.nprd_rg.name
  location                 = data.azurerm_resource_group.nprd_rg.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  sftp_enabled                    = false

  # Network Security Configuration
  # allowed_ip_rules     = []  # No specific IP rules needed - COMMENTED OUT DUE TO SERVICE ENDPOINT ISSUE
  # allowed_subnet_ids   = []  # Will use subnet_id from private endpoint - COMMENTED OUT DUE TO SERVICE ENDPOINT ISSUE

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
    "vnet-bg-nprod-flow-logs"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.nprd_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-salogbgnprod-blob"
      connection_name  = "pe-salogbgnprod-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "salogbgnprod-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-salogbgnprod-file"
      connection_name  = "pe-salogbgnprod-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "salogbgnprod-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Log Storage"
    BIA     = "Low"
  })
}
