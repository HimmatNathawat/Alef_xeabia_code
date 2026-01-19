# Storage Accounts Configuration
# Creates 4 storage accounts with container segregation based on bucket categories

# Common tags
locals {
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}
data "azurerm_storage_account" "sa" {
  name                = "nprdsalog"
  resource_group_name = data.azurerm_resource_group.nprd_rg.name
}
# Data source for Log Analytics workspace
data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.dns_nprod
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}
# Data source for NPRD resource group
data "azurerm_resource_group" "nprd_rg" {
  name = "rg-nprd"
}

# Data source for NPRD virtual network
data "azurerm_virtual_network" "nprd_vnet" {
  name                = "vnet-nprd"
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
  provider            = azurerm.dns_nprod
}

data "azurerm_private_dns_zone" "nprod_hub_file_zone" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.dns_nprod
}

data "azurerm_private_dns_zone" "nprod_hub_table_zone" {
  name                = "privatelink.table.core.windows.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.dns_nprod
}

data "azurerm_private_dns_zone" "nprod_hub_queue_zone" {
  name                = "privatelink.queue.core.windows.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.dns_nprod
}

# 1. NPRD Application Storage Account (nprdsaapplication)
module "nprdsaapplication" {
  source = "../../../../module/azure/storage-account"
  
  # Basic Configuration
  storage_account_name = "nprdsaapplication"
  resource_group_name  = data.azurerm_resource_group.nprd_rg.name
  location            = data.azurerm_resource_group.nprd_rg.location
  account_tier        = "Standard"
  account_replication_type = "GRS"
  account_kind        = "StorageV2"
  
  # Security Configuration
  allow_nested_items_to_be_public = true
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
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
  versioning_enabled       = true
  change_feed_enabled      = true
  change_feed_retention_days = 30
  delete_retention_days    = 30
  container_delete_retention_days = 7
  container_access_type    = "private"
  
  # Application-related containers
  container_names = [
    "wolves-students-qr-pdf",
    "alefsharedfiles",
    "intermediate-bucket-nprd",
    "nprd-draft-data",
    "styleguide-nprd-alefed-com",
    "authoring-audit-trail-frontend",
    "alef-announcement-attachment-src",
    "file-transfer-dest",
    "alef-nprd-content",
    "alef-assignments-nprd",
    "alef-nprd-assignment",
    "alef-nprd-static-content",
    "backstage-bucket",
    "alef-us-sync",
    "alef-assigments-poc",
    "alef-content-replication-test-src",
    "file-transfer-source",
    "fileservice-destination-nprd",
    "alef-announcement-attachment-dest",
    "guardian-paper-registration-nprd",
    "alef-content",
    "alef-style-guide-static-app",
    "nprd-sis-csv",
    "rhinos-automation",
    "alef-intermediary-nprd",
    "alef-ina-sync",
    "rhinos-test-automation",
    "alef-moe-sync"
  ]
  
  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id              = data.azurerm_subnet.nprd_subnet.id
  
  private_endpoints = {
    blob = {
      endpoint_name     = "pe-nprdsaapplication-blob"
      connection_name   = "pe-nprdsaapplication-blob-connection"
      subresource_name  = "blob"
      dns_zone_group = {
        group_name  = "nprdsaapplication-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name     = "pe-nprdsaapplication-file"
      connection_name   = "pe-nprdsaapplication-file-connection"
      subresource_name  = "file"
      dns_zone_group = {
        group_name  = "nprdsaapplication-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_file_zone.id
      }
    }
  }
  
  # Diagnostic Settings are not supported as direct attributes here.
  # Please configure diagnostic settings using a separate resource if needed.
  enable_diagnostic_settings = true
  storage_account_id_sa = data.azurerm_storage_account.sa.id

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 2. NPRD Log Storage Account (nprdsalog)
module "nprdsalog" {
  source = "../../../../module/azure/storage-account"
  
  # Basic Configuration
  storage_account_name = "nprdsalog"
  resource_group_name  = data.azurerm_resource_group.nprd_rg.name
  location            = data.azurerm_resource_group.nprd_rg.location
  account_tier        = "Standard"
  account_replication_type = "GRS"
  account_kind        = "StorageV2"
  
  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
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
  versioning_enabled       = true
  change_feed_enabled      = true
  change_feed_retention_days = 30
  delete_retention_days    = 30
  container_delete_retention_days = 7
  container_access_type    = "private"
  
  # Log-related containers
  container_names = [
    "playwright-report-alef",
    "jenkins-qa-reports",
    "alef-nexus-s3"
  ]
  
  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id              = data.azurerm_subnet.nprd_subnet.id
  
  private_endpoints = {
    blob = {
      endpoint_name     = "pe-nprdsalog-blob"
      connection_name   = "pe-nprdsalog-blob-connection"
      subresource_name  = "blob"
      dns_zone_group = {
        group_name  = "nprdsalog-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name     = "pe-nprdsalog-file"
      connection_name   = "pe-nprdsalog-file-connection"
      subresource_name  = "file"
      dns_zone_group = {
        group_name  = "nprdsalog-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_file_zone.id
      }
    }
  }
  
  # Diagnostic Settings
  enable_diagnostic_settings = true
  storage_account_id_sa = data.azurerm_storage_account.sa.id

  tags = merge(local.tags, {
    Purpose = "Log Storage"
    BIA     = "Low"
  })
}

# 3. NPRD Operation Storage Account (nprdsaoperation)
module "nprdsaoperation" {
  source = "../../../../module/azure/storage-account"
  
  # Basic Configuration
  storage_account_name = "nprdsaoperation"
  resource_group_name  = data.azurerm_resource_group.nprd_rg.name
  location            = data.azurerm_resource_group.nprd_rg.location
  account_tier        = "Standard"
  account_replication_type = "GRS"
  account_kind        = "StorageV2"
  
  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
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
  versioning_enabled       = true
  change_feed_enabled      = true
  change_feed_retention_days = 30
  delete_retention_days    = 30
  container_delete_retention_days = 7
  container_access_type    = "private"
  
  # Operation-related containers
  container_names = [
    "alef-releases",
    "alef-devops-tools-nprd"
  ]
  
  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id              = data.azurerm_subnet.nprd_subnet.id
  
  private_endpoints = {
    blob = {
      endpoint_name     = "pe-nprdsaoperation-blob"
      connection_name   = "pe-nprdsaoperation-blob-connection"
      subresource_name  = "blob"
      dns_zone_group = {
        group_name  = "nprdsaoperation-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name     = "pe-nprdsaoperation-file"
      connection_name   = "pe-nprdsaoperation-file-connection"
      subresource_name  = "file"
      dns_zone_group = {
        group_name  = "nprdsaoperation-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_file_zone.id
      }
    }
  }
  
  # Diagnostic Settings
  enable_diagnostic_settings = true
  storage_account_id_sa = data.azurerm_storage_account.sa.id

  tags = merge(local.tags, {
    Purpose = "Operation Storage"
    BIA     = "Medium"
  })
}

# 4. NPRD Backup Storage Account (nprdsabackup) - for future backup needs
module "nprdsabackup" {
  source = "../../../../module/azure/storage-account"
  
  # Basic Configuration
  storage_account_name = "nprdsabackup"
  resource_group_name  = data.azurerm_resource_group.nprd_rg.name
  location            = data.azurerm_resource_group.nprd_rg.location
  account_tier        = "Standard"
  account_replication_type = "GRS"
  account_kind        = "StorageV2"
  
  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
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
  versioning_enabled       = true
  change_feed_enabled      = true
  change_feed_retention_days = 30
  delete_retention_days    = 30
  container_delete_retention_days = 7
  container_access_type    = "private"
  
  # Backup containers (empty for now, can be populated as needed)
  container_names = []
  
  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id              = data.azurerm_subnet.nprd_subnet.id
  
  private_endpoints = {
    blob = {
      endpoint_name     = "pe-nprdsabackup-blob"
      connection_name   = "pe-nprdsabackup-blob-connection"
      subresource_name  = "blob"
      dns_zone_group = {
        group_name  = "nprdsabackup-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name     = "pe-nprdsabackup-file"
      connection_name   = "pe-nprdsabackup-file-connection"
      subresource_name  = "file"
      dns_zone_group = {
        group_name  = "nprdsabackup-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_file_zone.id
      }
    }
  }
  
  # Diagnostic Settings
  enable_diagnostic_settings = true
  storage_account_id_sa = data.azurerm_storage_account.sa.id
  
  tags = merge(local.tags, {
    Purpose = "Backup Storage"
    BIA     = "High"
  })
}

# 5. NPRD Function App Storage Account (nprdsafunctionapp)
module "nprdsafunctionapp" {
  source = "../../../../module/azure/storage-account"
  
  # Basic Configuration
  storage_account_name = "nprdsafunctionapp"
  resource_group_name  = data.azurerm_resource_group.nprd_rg.name
  location            = data.azurerm_resource_group.nprd_rg.location
  account_tier        = "Standard"
  account_replication_type = "GRS"
  account_kind        = "StorageV2"
  
  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
  sftp_enabled                    = false
  
  # CORS Configuration
  cors_allowed_headers    = ["*"]
  cors_allowed_methods    = ["DELETE", "GET", "HEAD", "MERGE", "POST", "OPTIONS", "PUT"]
  cors_allowed_origins    = ["*"]
  cors_exposed_headers    = ["*"]
  cors_max_age_in_seconds = 200
  
  # Blob Configuration
  versioning_enabled       = true
  change_feed_enabled      = true
  change_feed_retention_days = 7
  delete_retention_days    = 7
  container_delete_retention_days = 7
  container_access_type    = "private"
  
  # Function App containers
  container_names = []
  
  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id              = data.azurerm_subnet.nprd_subnet.id
  
  private_endpoints = {
    blob = {
      endpoint_name    = "pe-nprdsafunctionapp-blob"
      connection_name  = "pe-conn-nprdsafunctionapp-blob"
      subresource_name = "blob"
      subnet_id        = data.azurerm_subnet.nprd_subnet.id
      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-nprdsafunctionapp-file"
      connection_name  = "pe-conn-nprdsafunctionapp-file"
      subresource_name = "file"
      subnet_id        = data.azurerm_subnet.nprd_subnet.id
      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_file_zone.id
      }
    }
    # table = {
    #   endpoint_name    = "pe-nprdsafunctionapp-table"
    #   connection_name  = "pe-conn-nprdsafunctionapp-table"
    #   subresource_name = "table"
    #   subnet_id        = data.azurerm_subnet.nprd_subnet.id
    #   dns_zone_group = {
    #     group_name  = "default"
    #     dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_table_zone.id
    #   }
    # }
    # queue = {
    #   endpoint_name    = "pe-nprdsafunctionapp-queue"
    #   connection_name  = "pe-conn-nprdsafunctionapp-queue"
    #   subresource_name = "queue"
    #   subnet_id        = data.azurerm_subnet.nprd_subnet.id
    #   dns_zone_group = {
    #     group_name  = "default"
    #     dns_zone_id = data.azurerm_private_dns_zone.nprod_hub_queue_zone.id
    #   }
    # }
  }
  
  # Diagnostic Settings
  enable_diagnostic_settings = true
  storage_account_id_sa = data.azurerm_storage_account.sa.id
  
  tags = merge(local.tags, {
    Purpose = "Function App Storage"
    BIA     = "Medium"
  })
}

