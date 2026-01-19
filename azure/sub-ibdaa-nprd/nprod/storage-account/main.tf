#drift check
locals {
  tags = {
    Purpose     = "storage-ibdaa-nprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

# Data source for ibdaa NPROD resource group
data "azurerm_resource_group" "rg_ibdaa_nprod" {
  name = "rg-ibdaa-nprod"
}

# Data source for ibdaa NPROD virtual network
data "azurerm_virtual_network" "vnet_ibdaa_nprod" {
  name                = "vnet-ibdaa-nprod"
  resource_group_name = data.azurerm_resource_group.rg_ibdaa_nprod.name
}

# Data source for ibdaa NPROD subnet
data "azurerm_subnet" "subnet_iaas" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_ibdaa_nprod.name
  resource_group_name  = data.azurerm_resource_group.rg_ibdaa_nprod.name
}

# Cross-subscription data sources for NPROD Hub DNS zones
data "azurerm_private_dns_zone" "blob_zone" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.dns_nprod
}

data "azurerm_private_dns_zone" "file_zone" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.dns_nprod
}



# 1. IBDAA nprd Log Storage Account (salogibdaanprod)
module "saloggcc" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "salogibdaanprod"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = "" # Intentionally set to empty because no existing storage account ID is required
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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

  shared_access_key_enabled = false

  # Log-related containers
  container_names = [
    "abjadiyat-academy",
    "abjadiyat-nonprod-infrastructure",
    "abjadiyat-pdf-reader",
    "abjadiyat-qa-bucket",
    "abjadiyat-sand-builds",
    "abjadiyat-sand-elb-logs",
    "abjadiyat-sand-logs",
    "alef-arena-dev",
    "datadog-forwarder-forwarderbucket-1orsbh8s2n80a",
    "dev-acd-alefarena-com",
    "dev-nprd-abjadiyat-com",
    "poc-reader",
    "vnet-ibdaa-nprod-flow-logs"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-salogibdaanprod-blob"
      connection_name  = "pe-salogibdaanprod-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "salogibdaanprod-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-salogibdaanprod-file"
      connection_name  = "pe-salogibdaanprod-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "salogibdaanprod-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.file_zone.id
      }
    }
  }


  tags = merge(local.tags, {
    Purpose = "Log Storage"
    BIA     = "Low"
  })
}

# 2. ibdaa Application Storage Account (ibdaanprd-saapplication)
module "ibdaanprd-saapplication" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "ibdaanprdsaapplication"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = "" # Intentionally set to empty because no existing storage account ID is required
  enable_diagnostic_settings = false
  # Security Configuration
  allow_nested_items_to_be_public = true 
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true 
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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
    "abjadiyat-dev-nprd",
    "abjadiyat-staging-nprd",
    "cms-dev-cloned-abjadiyat-com",
    "cms-perf-cloned-abjadiyat-com",
    "cms-staging-cloned-abjadiyat-com",
    "principal-dev-cloned-abjadiyat-com",
    "principal-perf-cloned-abjadiyat-com",
    "principal-staging-cloned-abjadiyat-com",
    "staging-nprd-abjadiyat-com",
    "students-dev-cloned-abjadiyat-com",
    "students-perf-cloned-abjadiyat-com",
    "students-staging-cloned-abjadiyat-com",
    "teachers-dev-cloned-abjadiyat-com",
    "teachers-perf-cloned-abjadiyat-com",
    "teachers-staging-cloned-abjadiyat-com"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-ibdaanprd-saapplication-blob"
      connection_name  = "pe-ibdaanprd-saapplication-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "ibdaanprd-saapplication-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-ibdaanprd-saapplication-file"
      connection_name  = "pe-ibdaanprd-saapplication-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "ibdaanprd-saapplication-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 3. ibdaa nprd Backup Storage Account (ibdaanprd-sabackup) - for future backup needs
module "ibdaanprd-sabackup" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "ibdaanprdsabackup"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = "" # Intentionally set to empty because no existing storage account ID is required
  enable_diagnostic_settings = false
  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = false
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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
  container_names = ["abjadiyat-dev-db-backups"]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-ibdaanprd-sabackup-blob"
      connection_name  = "pe-ibdaanprd-sabackup-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "ibdaanprd-sabackup-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-ibdaanprd-sabackup-file"
      connection_name  = "pe-ibdaanprd-sabackup-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "ibdaanprd-sabackup-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Backup Storage"
    BIA     = "High"
  })
}

# 4. CMS Dev Cloned Storage Account
module "cmsdevcloned" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "cmsdevcloned"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = ""
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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
  delete_retention_days           = 7
  container_delete_retention_days = 7
  container_access_type           = "private"

  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "cms-dev-cloned-pe"
      connection_name  = "pe-cmsdevcloned-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "cmsdevcloned-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 5. CMS Staging Cloned Storage Account
module "cmsstagingcloned" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "cmsstagingcloned"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = ""
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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

  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-cmsstagingcloned-blob"
      connection_name  = "pe-cmsstagingcloned-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "cmsstagingcloned-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 6. Dev NPRD Storage Account
module "devnprd" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "devnprd"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = ""
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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

  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-devnprd-blob"
      connection_name  = "pe-devnprd-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "devnprd-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-devnprd-file"
      connection_name  = "pe-devnprd-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "devnprd-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 7. Principal Dev Cloned Storage Account
module "principaldevcloned" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "principaldevcloned"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = ""
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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

  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-principaldevcloned-blob"
      connection_name  = "pe-principaldevcloned-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "principaldevcloned-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 8. Principal Staging Cloned Storage Account
module "principalstagingcloned" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "principalstagingcloned"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = ""
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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

  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-principalstagingcloned-blob"
      connection_name  = "pe-principalstagingcloned-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "principalstagingcloned-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 9. Staging NPRD Storage Account
module "stagingnprd" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "stagingnprd"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = ""
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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

  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-stagingnprd-blob"
      connection_name  = "pe-stagingnprd-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "stagingnprd-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 10. Students WebGL Storage Account
module "studentswebgl" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "studentswebgl"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = ""
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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

  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-studentswebgl-blob"
      connection_name  = "pe-studentswebgl-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "studentswebgl-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 11. Teachers Dev Cloned Storage Account
module "teachersdevcloned" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "teachersdevcloned"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = ""
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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

  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-teachersdevcloned-blob"
      connection_name  = "pe-teachersdevcloned-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "teachersdevcloned-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 12. Teachers Staging Cloned Storage Account
module "teachersstagingcloned" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "teachersstagingcloned"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = ""
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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

  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-teachersstagingcloned-blob"
      connection_name  = "pe-teachersstagingcloned-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "teachersstagingcloned-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

# 13. Teachers WebGL Storage Account
module "teacherswebgl" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "teacherswebgl"
  resource_group_name      = data.azurerm_resource_group.rg_ibdaa_nprod.name
  location                 = data.azurerm_resource_group.rg_ibdaa_nprod.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  account_kind             = "StorageV2"

  storage_account_id_sa      = ""
  enable_diagnostic_settings = false

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

  # Static Website Configuration
  enable_static_website = true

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

  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.subnet_iaas.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-teacherswebgl-blob"
      connection_name  = "pe-teacherswebgl-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "teacherswebgl-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.blob_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })
}

