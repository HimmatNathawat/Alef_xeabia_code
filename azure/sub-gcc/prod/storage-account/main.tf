locals {
  tags = {
    Purpose     = "storage-gcc-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"  
  }
}

# Data source for GCC resource group
data "azurerm_resource_group" "rg_gcc" {
  name = "rg-gcc"
}

# Data source for GCC virtual network
data "azurerm_virtual_network" "vnet_gcc" {
  name                = "vnet-gcc"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
}

# Data source for GCC subnet
data "azurerm_subnet" "subnet_iaas" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
}

# Cross-subscription data sources for NPROD Hub DNS zones
data "azurerm_private_dns_zone" "blob_zone" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.global_shared
}

data "azurerm_private_dns_zone" "file_zone" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.global_shared
}

data "azurerm_storage_account" "sa" {
  name                = "saloggcc"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.global_shared
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# 1. GCC Log Storage Account (saloggcc)
module "saloggcc" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "saloggcc"
  resource_group_name      = data.azurerm_resource_group.rg_gcc.name
  location                 = data.azurerm_resource_group.rg_gcc.location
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

  shared_access_key_enabled = true

  # Log-related containers
  container_names = [
    "vnet-gcc-flow-logs",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-ap-northeast-1",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-ap-northeast-2",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-ap-south-1",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-ap-southeast-1",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-ap-southeast-2",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-ca-central-1",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-eu-central-1",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-eu-north-1",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-eu-west-1",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-eu-west-2",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-eu-west-3",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-sa-east-1",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-us-east-1",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-us-east-2",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-us-west-1",
    "alef-gcc-aws-config-alternate-vpc-flow-logs-us-west-2",
    "demo-sis-csvs-server-access-logs",
    "gcc-waf-logs",
    "schools-sis-csvs-server-access-logs"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-saloggcc-blob"
      connection_name  = "pe-saloggcc-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "saloggcc-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-saloggcc-file"
      connection_name  = "pe-saloggcc-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "saloggcc-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.file_zone.id
      }
    }
  }

  # Diagnostic Settings
  enable_diagnostic_settings = true
  storage_account_id_sa      = data.azurerm_storage_account.sa.id

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    unavailable        = { enabled = true, threshold = 99, severity = 0 }
    capacity_critical  = { enabled = true, threshold = 90, severity = 1, window_size = "PT1H" }
    capacity_warning   = { enabled = true, threshold = 80, severity = 2, window_size = "PT1H" }
    latency_high       = { enabled = true, threshold = 1000, severity = 2 }
    transaction_volume = { enabled = true, severity = 2, alert_sensitivity = "Medium" }
  }

  tags = merge(local.tags, {
    Purpose = "Log Storage"
    BIA     = "Low"
  })
}

# 2. gcc Application Storage Account (gcc-saapplication)
module "gcc-saapplication" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "saapplicationgcc"
  resource_group_name      = data.azurerm_resource_group.rg_gcc.name
  location                 = data.azurerm_resource_group.rg_gcc.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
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

  # Application-related containers
  container_names = [
    "alef-demo-announcement-attachment-dest",
    "alef-demo-assignment",
    "alef-demo-file-service-dest",
    "alef-schools-announcement-attachment-dest",
    "alef-schools-assignment",
    "alef-schools-file-service-dest",
    "demo-sis-csvs",
    "schools-db-certs",
    "schools-sis-csvs"
  ]


  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-gcc-saapplication-blob"
      connection_name  = "pe-gcc-saapplication-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "gcc-saapplication-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-gcc-saapplication-file"
      connection_name  = "pe-gcc-saapplication-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "gcc-saapplication-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.file_zone.id
      }
    }
  }

  # Diagnostic Settings
  enable_diagnostic_settings = true
  storage_account_id_sa      = data.azurerm_storage_account.sa.id

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    unavailable        = { enabled = true, threshold = 99, severity = 0 }
    capacity_critical  = { enabled = true, threshold = 90, severity = 1, window_size = "PT1H" }
    capacity_warning   = { enabled = true, threshold = 80, severity = 2, window_size = "PT1H" }
    latency_high       = { enabled = true, threshold = 1000, severity = 2 }
    transaction_volume = { enabled = true, severity = 2, alert_sensitivity = "Medium" }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 3. gcc Backup Storage Account (gcc-sabackup) - for future backup needs
module "gcc-sabackup" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "sabackupgcc"
  resource_group_name      = data.azurerm_resource_group.rg_gcc.name
  location                 = data.azurerm_resource_group.rg_gcc.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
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

  # Backup containers (empty for now, can be populated as needed)
  container_names = [
    "gcc-database-backup",
    "demo-database-backup"
  ]


  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-gcc-sabackup-blob"
      connection_name  = "pe-gcc-sabackup-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "gcc-sabackup-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-gcc-sabackup-file"
      connection_name  = "pe-gcc-sabackup-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "gcc-sabackup-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.file_zone.id
      }
    }
  }

  # Diagnostic Settings
  enable_diagnostic_settings = true
  storage_account_id_sa      = data.azurerm_storage_account.sa.id

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    unavailable        = { enabled = true, threshold = 99, severity = 0 }
    capacity_critical  = { enabled = true, threshold = 90, severity = 1, window_size = "PT1H" }
    capacity_warning   = { enabled = true, threshold = 80, severity = 2, window_size = "PT1H" }
    latency_high       = { enabled = true, threshold = 1000, severity = 2 }
    transaction_volume = { enabled = true, severity = 2, alert_sensitivity = "Medium" }
  }

  tags = merge(local.tags, {
    Purpose = "Backup Storage"
    BIA     = "High"
  })
}

# 4. gcc funcation app  Storage Account (gccsafunctionapp) 
module "gcc-safunctionapp" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "gccsafunctionapp"
  resource_group_name      = data.azurerm_resource_group.rg_gcc.name
  location                 = data.azurerm_resource_group.rg_gcc.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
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

  # Backup containers (empty for now, can be populated as needed)
  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-gcc-safunctionapp-blob"
      connection_name  = "pe-gcc-safunctionapp-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "gcc-safunctionapp-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-gcc-safunctionapp-file"
      connection_name  = "pe-gcc-safunctionapp-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "gcc-safunctionapp-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.file_zone.id
      }
    }
  }

  # Diagnostic Settings
  enable_diagnostic_settings = true
  storage_account_id_sa      = data.azurerm_storage_account.sa.id

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    unavailable        = { enabled = true, threshold = 99, severity = 0 }
    capacity_critical  = { enabled = true, threshold = 90, severity = 1, window_size = "PT1H" }
    capacity_warning   = { enabled = true, threshold = 80, severity = 2, window_size = "PT1H" }
    latency_high       = { enabled = true, threshold = 1000, severity = 2 }
    transaction_volume = { enabled = true, severity = 2, alert_sensitivity = "Medium" }
  }

  tags = merge(local.tags, {
    Purpose = "funcation app Storage"
    BIA     = "High"
  })
}

