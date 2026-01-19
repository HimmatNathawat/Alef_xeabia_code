locals {
  tags = {
    Purpose     = "ibdaa-prod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }

  new_storage_accounts = {
    principal      = "principalabjadiyat"
    teachers       = "teachersabjadiyat"
    prod           = "prodabjadiyat"
    teachers_webgl = "teacherswebglabjadiyat"
    students       = "studentsabjadiyat"
    students_perf  = "studentsperf"
    cms            = "cmsabjadiyat"
  }

  # Container configuration for each storage account
  # Add containers as needed for each storage account
  new_storage_accounts_containers = {
    principal      = []
    teachers       = []
    prod           = []
    teachers_webgl = []
    students       = []
    students_perf  = []
    cms            = []
  }

  # Container access type for each storage account
  # Valid values: "private", "blob", "container"
  new_storage_accounts_container_access_type = {
    principal      = "private"
    teachers       = "private"
    prod           = "private"
    teachers_webgl = "private"
    students       = "private"
    students_perf  = "private"
    cms            = "private"
  }
}

# Data source for ibdaa-prod resource group
data "azurerm_resource_group" "rg_ibdaa_prod" {
  name = "rg-ibdaa-prod"
}

# Data source for ibdaa virtual network
data "azurerm_virtual_network" "ibdaa_prod_vnet" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_prod.name
}

# Data source for ibdaa subnet
data "azurerm_subnet" "ibdaa_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.ibdaa_prod_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_prod.name
}

# Cross-subscription data sources for ibdaa Hub DNS zones
data "azurerm_private_dns_zone" "prod_hub_blob_zone" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.dns_prod
}

data "azurerm_private_dns_zone" "prod_hub_file_zone" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.dns_prod
}


# 1. ibdaa Application Storage Account (ibdaaprod-saapplication)
module "ibdaaprod-saapplication" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "ibdaaprodsaapplication"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_prod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_prod.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = false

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
    "abajdiyat-prod-v5-backup",
    "abjadiyat-dev",
    "abjadiyat-fallback-pages",
    "abjadiyat-legal",
    "abjadiyat-perf-v1",
    "abjadiyat-prod-v5",
    "abjadiyat-production",
    "abjadiyat-staging",
    "abjadiyat-com",
    "cms-staging-abjadiyat-com",
    "cms-abjadiyat-com",
    "parent-abjadiyat-com",
    "principal-dev-abjadiyat-com",
    "principal-perf-abjadiyat-com",
    "principal-staging-abjadiyat-com",
    "principal-abjadiyat-com",
    "staging-abjadiyat-com",
    "students-perf-abjadiyat-com",
    "students-staging-abjadiyat-com",
    "students-abjadiyat-com",
    "teachers-perf-abjadiyat-com",
    "teachers-staging-abjadiyat-com",
    "teachers-webgl-abjadiyat-com",
    "teachers-abjadiyat-com",
    "test-content-loader"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.ibdaa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-ibdaaprod-saapplication-blob"
      connection_name  = "pe-ibdaaprod-saapplication-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "ibdaaprod-saapplication-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-ibdaaprod-saapplication-file"
      connection_name  = "pe-ibdaaprod-saapplication-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "ibdaaprod-saapplication-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })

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
}

# 2. ibdaa Log Storage Account (ibdaaprod-salog)
module "ibdaaprod-salog" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "salogibdaaprod"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_prod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_prod.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = false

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
    "abjadiyat-external-bucket",
    "abjadiyat-infrastructure",
    "abjadiyat-lb-logs",
    "abjadiyat-logs",
    "abjadiyat-perf-logs",
    "abjadiyat-resources",
    "alefarena-com",
    "city-builder",
    "cms-perf-abjadiyat-com"
  ]


  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.ibdaa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-ibdaaprod-salog-blob"
      connection_name  = "pe-ibdaaprod-salog-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "ibdaaprod-salog-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-ibdaaprod-salog-file"
      connection_name  = "pe-ibdaaprod-salog-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "ibdaaprod-salog-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Log Storage"
    BIA     = "Low"
  })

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
}

# 3. ibdaa Backup Storage Account (ibdaaprod-sabackup) - for future backup needs
module "ibdaaprod-sabackup" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "ibdaaprodsabackup"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_prod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_prod.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = false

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
    "abjadiyat-builds",
  "abjadiyat-db-backups"]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.ibdaa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-ibdaaprod-sabackup-blob"
      connection_name  = "pe-ibdaaprod-sabackup-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "ibdaaprod-sabackup-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-ibdaaprod-sabackup-file"
      connection_name  = "pe-ibdaaprod-sabackup-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "ibdaaprod-sabackup-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Backup Storage"
    BIA     = "High"
  })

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
}


module "teachersperf-saapplication" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "ibdaaperfteacherswebsa"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_prod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_prod.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = false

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
    "perf"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.ibdaa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-ibdaaperf-teacherswebsa-blob"
      connection_name  = "pe-ibdaaperf-teacherswebsa-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "ibdaaperf-teacherswebsa-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-ibdaaperf-teacherswebsa-file"
      connection_name  = "pe-ibdaaperf-teacherswebsa-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "ibdaaperf-teacherswebsa-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })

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
}

module "new_storage_accounts" {
  for_each = local.new_storage_accounts
  source   = "../../../../module/azure/storage-account"

  storage_account_name     = each.value
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_prod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_prod.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

  cors_allowed_headers    = ["*"]
  cors_allowed_methods    = ["DELETE", "GET", "HEAD", "MERGE", "POST", "OPTIONS", "PUT"]
  cors_allowed_origins    = ["*"]
  cors_exposed_headers    = ["*"]
  cors_max_age_in_seconds = 200

  versioning_enabled              = true
  change_feed_enabled             = true
  change_feed_retention_days      = 30
  delete_retention_days           = 30
  container_delete_retention_days = 7
  container_access_type           = lookup(local.new_storage_accounts_container_access_type, each.key, "private")

  # Containers for this storage account
  container_names = lookup(local.new_storage_accounts_containers, each.key, [])

  # Enable private endpoints
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.ibdaa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-${each.value}-blob"
      connection_name  = "pe-${each.value}-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "${each.value}-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-${each.value}-file"
      connection_name  = "pe-${each.value}-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "${each.value}-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.prod_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "IBDAA Prod Storage Accounts"
    BIA     = "Medium"
  })
}
