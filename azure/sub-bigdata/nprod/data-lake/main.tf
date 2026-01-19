# Storage Accounts Configuration
# Creates 4 storage accounts with container segregation based on bucket categories
 
# Common tags
locals {
  tags = {
    Purpose     = "ALDS-bigdata-nonprod"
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
 
data "azurerm_resource_group" "rg_monitoring" {
  provider = azurerm.sub_conn
  name     = "rg-monitoring"
}
 
data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.sub_conn
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}
 
# Cross-subscription data sources for NPROD Hub DNS zones
data "azurerm_private_dns_zone" "nprod_hub_blob_zone" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.sub_conn
}
 
data "azurerm_private_dns_zone" "nprod_hub_dfs_zone" {
  name                = "privatelink.dfs.core.windows.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.sub_conn
}
 
data "azurerm_private_dns_zone" "nprod_hub_web_zone" {
  name                = "privatelink.web.core.windows.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.sub_conn
}

# Storage account to receive diagnostics (salogbgnprod)
data "azurerm_storage_account" "salog" {
  name                = "salogbgnprod"
  resource_group_name = data.azurerm_resource_group.nprd_rg.name
}
# 1. NPRD Data lake Storage Account
module "datalake" {
  source = "../../../../module/azure/data-lake"
 
  # Basic Configuration
  storage_account_name       = "dlsbgnprod"
  resource_group_name        = data.azurerm_resource_group.nprd_rg.name
  location                   = data.azurerm_resource_group.nprd_rg.location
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
    "alef-bigdata-aws-config",
    "alef-bigdata-aws-config-alternate-vpc-flow-logs-eu-central-1",
    "alef-bigdata-emr",
    "alef-bigdata-frankfurt-metastore",
    "alef-bigdata-nprd",
    "alef-hawks-nprd",
    "alef-nprd-airflowdags",
    "aleftesting",
    "devops-lambda-frankfurt"
  ]
 
  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.nprd_subnet.id
 
  private_endpoints = {
    blob = {
      endpoint_name    = "pe-dlsbgnprod-blob"
      connection_name  = "pe-dlsbgnprod-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "dlsbgnprod-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_blob_zone.id
      }
    }
 
    dfs = {
      endpoint_name    = "pe-dlsbgnprod-dfs"
      connection_name  = "pe-dlsbgnprod-dfs-connection"
      subresource_name = "dfs"
      dns_zone_group = {
        group_name  = "dlsbgnprod-dfs-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_dfs_zone.id
      }
    }
 
    web = {
      endpoint_name    = "pe-dlsbgnprod-web"
      connection_name  = "pe-dlsbgnprod-web-connection"
      subresource_name = "web"
      dns_zone_group = {
        group_name  = "dlsbgnprod-web-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_web_zone.id
      }
    }
  }
 
  tags = local.tags
}

# Storage Management Policy for Data Lake Storage Account

resource "azurerm_storage_management_policy" "dlsbgnprod_policy" {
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

  # ======================================================================
  # SPECIAL PREFIX RULES (explicit prefix_match targetting container/prefix)
  # Note: these rules are more specific and will apply to matching prefixes.
  # ======================================================================

  # alef-bigdata-emr: cluster-logs/ -> delete after 30 days
  rule {
    name    = "alef-bigdata-emr-cluster-logs-delete-30d"
    enabled = true
    filters {
      prefix_match = ["alef-bigdata-emr/cluster-logs/"]
      blob_types   = ["blockBlob"]
    }
    actions {
      base_blob {
        delete_after_days_since_modification_greater_than = 30
      }
    }
  }

  # alef-bigdata-emr: temp_redshift/ -> delete after 1 day
  rule {
    name    = "alef-bigdata-emr-temp-redshift-delete-1d"
    enabled = true
    filters {
      prefix_match = ["alef-bigdata-emr/temp_redshift/"]
      blob_types   = ["blockBlob"]
    }
    actions {
      base_blob {
        delete_after_days_since_modification_greater_than = 1
      }
    }
  }

  # ======================================================================
  # Other containers with "full bucket" default — no per-prefix delete rule needed
  # These will rely on the account-wide default (60 days -> Cool)
  # Listed here for clarity (optional)
  # ======================================================================

  rule {
    name    = "ai-char-test-default-move-to-cool-60d"
    enabled = true
    filters {
      prefix_match = ["ai-char-test/"]
      blob_types   = ["blockBlob"]
    }
    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 60
      }
    }
  }

  rule {
    name    = "alef-bigdata-frankfurt-metastore-default-move-to-cool-60d"
    enabled = true
    filters {
      prefix_match = ["alef-bigdata-frankfurt-metastore/"]
      blob_types   = ["blockBlob"]
    }
    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 60
      }
    }
  }

  
  rule {
    name    = "alef-bigdata-nprd-default-move-to-cool-60d"
    enabled = true
    filters {
      prefix_match = ["alef-bigdata-nprd/"]
      blob_types   = ["blockBlob"]
    }
    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 60
      }
    }
  }

  rule {
    name    = "alef-hawks-nprd-default-move-to-cool-60d"
    enabled = true
    filters {
      prefix_match = ["alef-hawks-nprd/"]
      blob_types   = ["blockBlob"]
    }
    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 60
      }
    }
  }

  rule {
    name    = "alef-nprd-airflowdags-default-move-to-cool-60d"
    enabled = true
    filters {
      prefix_match = ["alef-nprd-airflowdags/"]
      blob_types   = ["blockBlob"]
    }
    actions {
      base_blob {
        tier_to_cool_after_days_since_modification_greater_than = 60
      }
    }
  }

}

