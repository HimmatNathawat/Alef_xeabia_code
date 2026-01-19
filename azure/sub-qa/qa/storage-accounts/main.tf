# Common tags
locals {
  tags = {
    Purpose     = "qa storage account to save vnet logs"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "QA"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

module "salogqa" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "salogqa"
  resource_group_name      = data.azurerm_resource_group.rg_qa.name
  location                 = data.azurerm_resource_group.rg_qa.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  sftp_enabled                    = false
  shared_access_key_enabled       = false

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
    "vnet-qa-flow-logs"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.qa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-salogqa-blob"
      connection_name  = "pe-salogqa-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "salogqa-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-salogqa-file"
      connection_name  = "pe-salogqa-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "salogqa-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Log Storage"
    BIA     = "Low"
  })

  storage_account_id_sa = module.saqalogs.storage_account_id
  depends_on            = [module.saqalogs]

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

# Application Storage Account (saqaapplication)
module "saqaapplication" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "saqaapplication"
  resource_group_name      = data.azurerm_resource_group.rg_qa.name
  location                 = data.azurerm_resource_group.rg_qa.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = true
  shared_access_key_enabled       = true
  sftp_enabled                    = false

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

  # Application containers
  container_names = [
    "learnatic-demo-content",
    "elasticbeanstalk-ap-southeast-1-758183984770",
    "test-alef",
    "alef-education-content",
    "alef-qa-aws-config-alternate-vpc-flow-logs-ap-southeast-1",
    "heap-dump-alef",
    "hurix-alef",
    "alef-demo-content",
    "s1-imrxnmr1a6-quarantine-eu-central-1",
    "alef-qa-azure-assignment",
    "perf-drafts-data",
    "thanos-sidecar-storage",
    "perf-test-dump",
    "intermediate-bucket-ccl-perf",
    "mcafee-trail-poc",
    "thanos-ccl-perf-eu-k8-bucket",
    "poc-alienvault-trail",
    "qa-school-side-nlb-lambda-bucket",
    "config-bucket-758183984770-frankfurt",
    "datadog-forwarderstack-1es2ueft7t-forwarderbucket-pk35tmwqwbcp",
    "thanos-ccl-perf-fr-k8-bucket",
    "thanos-qa-bucket",
    "alef-authoring-audit-trail-frontend",
    "alef-edia",
    "alef-file-share",
    "alef-qa-content",
    "alef-qa-assignment",
    "alef-qa-static-content",
    "alef-file-service-bucket-tenant",
    "guardian-qa-prod",
    "alef-file-service-bucket-shared",
    "alef-fortigate-fw-qa-uae",
    "alef-qa-generate-students-qr-pdfs",
    "marketplace-service-dst-bucket",
    "marketplace-service-source-bucket",
    "file-service-qa-old-cloudfront"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.qa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-saqaapplication-blob"
      connection_name  = "pe-saqaapplication-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "saqaapplication-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-saqaapplication-file"
      connection_name  = "pe-saqaapplication-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "saqaapplication-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Application Storage"
    BIA     = "Medium"
  })

  storage_account_id_sa = module.saqalogs.storage_account_id
  depends_on            = [module.saqalogs]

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

# Logs Storage Account (saqalogs)
module "saqalogs" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "saqalogs"
  resource_group_name      = data.azurerm_resource_group.rg_qa.name
  location                 = data.azurerm_resource_group.rg_qa.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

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

  # Log containers
  container_names = [
    "elasticbeanstalk-ap-south-1-758183984770",
    "alef-qa-aws-config-alternate-vpc-flow-logs-ap-south-1",
    "aws-waf-logs-alef-qa",
    "alef-datadog-log-archives",
    "alef-qa-alb-logs",
    "alef-qa-log-archives"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.qa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-saqalogs-blob"
      connection_name  = "pe-saqalogs-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "saqalogs-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-saqalogs-file"
      connection_name  = "pe-saqalogs-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "saqalogs-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Logs Storage"
    BIA     = "Low"
  })

  storage_account_id_sa = module.saqalogs.storage_account_id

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

# Operation Storage Account (saqaoperation)
module "saqaoperation" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "saqaoperation"
  resource_group_name      = data.azurerm_resource_group.rg_qa.name
  location                 = data.azurerm_resource_group.rg_qa.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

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

  # Operation containers
  container_names = [
    "alef-multipart-poc",
    "alef-devops-tools-qa"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.qa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-saqaoperation-blob"
      connection_name  = "pe-saqaoperation-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "saqaoperation-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-saqaoperation-file"
      connection_name  = "pe-saqaoperation-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "saqaoperation-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Operation Storage"
    BIA     = "Medium"
  })

  storage_account_id_sa = module.saqalogs.storage_account_id
  depends_on            = [module.saqalogs]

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

# Backup Storage Account (saqabackup)
module "saqabackup" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "saqabackup"
  resource_group_name      = data.azurerm_resource_group.rg_qa.name
  location                 = data.azurerm_resource_group.rg_qa.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  shared_access_key_enabled       = true
  sftp_enabled                    = false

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

  # Backup containers
  container_names = [
    "alef-db-preview-backup",
    "alef-db-school-backup",
    "alef-db-dev-backup",
    "consul-prd-cloud-bkp",
    "alef-db-tst2-backup",
    "sal-alefed-image",
    "alef-db-acc-backup",
    "alef-db-tst-backup",
    "alef-learn-db-backup",
    "alef-db-prd-backup",
    "alef-contents-backup",
    "cf-templates-ievbve6cefb5-eu-central-1",
    "alef-db-swarm-qa-backup",
    "alef-db-ccl-backup",
    "alef-graphenedb-backup-qa",
    "alef-db-maplewood-backup",
    "alef-kube-sec-backup-qa"
  ]

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.qa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-saqabackup-blob"
      connection_name  = "pe-saqabackup-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "saqabackup-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-saqabackup-file"
      connection_name  = "pe-saqabackup-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "saqabackup-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Backup Storage"
    BIA     = "High"
  })

  storage_account_id_sa = module.saqalogs.storage_account_id
  depends_on            = [module.saqalogs]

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

module "alefqasafunctionapp" {
  source = "../../../../module/azure/storage-account"

  # Basic Configuration
  storage_account_name     = "alefqasafunctionapp"
  resource_group_name      = data.azurerm_resource_group.rg_qa.name
  location                 = data.azurerm_resource_group.rg_qa.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security Configuration
  allow_nested_items_to_be_public = false
  min_tls_version                 = "TLS1_2"
  public_network_access_enabled   = false
  sftp_enabled                    = false
  shared_access_key_enabled       = false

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
  container_names = []

  # Private Endpoint Configuration
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.qa_subnet.id

  private_endpoints = {
    blob = {
      endpoint_name    = "pe-alefqasafunctionapp-blob"
      connection_name  = "pe-alefqasafunctionapp-blob-connection"
      subresource_name = "blob"
      dns_zone_group = {
        group_name  = "alefqasafunctionapp-blob-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_blob_zone.id
      }
    }
    file = {
      endpoint_name    = "pe-alefqasafunctionapp-file"
      connection_name  = "pe-alefqasafunctionapp-file-connection"
      subresource_name = "file"
      dns_zone_group = {
        group_name  = "alefqasafunctionapp-file-dns-zone-group"
        dns_zone_id = data.azurerm_private_dns_zone.qa_hub_file_zone.id
      }
    }
  }

  tags = merge(local.tags, {
    Purpose = "Function App Storage Acc"
    BIA     = "Low"
  })

  storage_account_id_sa = module.saqalogs.storage_account_id
  depends_on            = [module.saqalogs]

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
