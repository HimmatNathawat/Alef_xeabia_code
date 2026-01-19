# Storage Accounts Configuration
# Creates 4 storage accounts with container segregation based on bucket categories
 
# Common tags
locals {
  tags = {
    Purpose     = "ALDS-bigdata-prod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}
 
# Data source for NPRD resource group
data "azurerm_resource_group" "prod_rg" {
  name = "rg-bg-prod"
}
 
# Data source for NPRD virtual network
data "azurerm_virtual_network" "prod_vnet" {
  name                = "vnet-bg-prod"
  resource_group_name = data.azurerm_resource_group.prod_rg.name
}
 
# Data source for NPRD subnet
data "azurerm_subnet" "prod_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  resource_group_name  = data.azurerm_resource_group.prod_rg.name
}
 
data "azurerm_resource_group" "rg_monitoring" {
  provider = azurerm.sub_conn
  name     = "rg-monitoring"
}
 
data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.sub_conn
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}
 
# Cross-subscription data sources for PROD Hub DNS zones
data "azurerm_private_dns_zone" "prod_hub_blob_zone" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.sub_conn
}
 
data "azurerm_private_dns_zone" "prod_hub_dfs_zone" {
  name                = "privatelink.dfs.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.sub_conn
}
 
data "azurerm_private_dns_zone" "prod_hub_web_zone" {
  name                = "privatelink.web.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.sub_conn
}

# Storage account to receive diagnostics (salogbgprod)
data "azurerm_storage_account" "salog" {
  name                = "salogbgprod"
  resource_group_name = data.azurerm_resource_group.prod_rg.name
}
# 1. PROD Data lake Storage Account
module "datalake" {
  source = "../../../../module/azure/data-lake"
 
  # Basic Configuration
  storage_account_name       = "dlsbgprod"
  resource_group_name        = data.azurerm_resource_group.prod_rg.name
  location                   = data.azurerm_resource_group.prod_rg.location
  account_tier               = "Standard"
  account_replication_type   = "GRS"
  account_kind               = "StorageV2"
  is_hns_enabled             = true
  storage_account_id = data.azurerm_storage_account.salog.id
  shared_access_key_enabled = true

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
  versioning_enabled              = false
  change_feed_enabled             = true
  change_feed_retention_days      = 30
  delete_retention_days           = 30
  container_delete_retention_days = 7
  container_access_type           = "private"
 
  # Application-related containers
  container_names = [
    "alef-bigdata-ireland",
    "alef-bigdata-ireland-metastore",
    "alef-bigdata-prod-databricks",
    "alef-cop28-bucket-backup-new",
    "alef-hawks-bi",
    "alef-prod-airflowdags",
    "bigdata-devops-terraform",
    "bigdata-tableau-activity-logs",
    "curio-external-bucket",
    "devops-lambda-ireland",
    "sam-databricks-audit-log",
    "tableau-image-role-feature"
  ]
 
  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.prod_subnet.id
 
  private_endpoints = {
    blob = {
      endpoint_name    = "pe-dlsbgprod-blob"
      connection_name  = "pe-dlsbgprod-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "dlsbgprod-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_blob_zone.id
      }
    }
 
    dfs = {
      endpoint_name    = "pe-dlsbgprod-dfs"
      connection_name  = "pe-dlsbgprod-dfs-connection"
      subresource_name = "dfs"
      dns_zone_group = {
        group_name  = "dlsbgprod-dfs-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_dfs_zone.id
      }
    }
 
    web = {
      endpoint_name    = "pe-dlsbgprod-web"
      connection_name  = "pe-dlsbgprod-web-connection"
      subresource_name = "web"
      dns_zone_group = {
        group_name  = "dlsbgprod-web-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_web_zone.id
      }
    }
  }
 
  tags = local.tags
}

# Storage Management Policy for Data Lake Storage Account

resource "azurerm_storage_management_policy" "dlsbgprod_policy" {
  storage_account_id = module.datalake.storage_account_id

  # ---------------------------------------------------------
  # DEFAULT RULE (account-wide): Hot -> Cool after 60 days
  # ---------------------------------------------------------
  rule {
    name    = "default-move-to-cool-after-60-days"
    enabled = true

    filters {
      prefix_match = [""]          # empty prefix applies to whole account
      blob_types   = ["blockBlob"]
    }

    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 60
      }
    }
  }
}

