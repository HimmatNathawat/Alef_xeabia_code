# Azure Data Lake Storage Gen2 Module

This Terraform module creates an Azure Data Lake Storage Gen2 account (Storage Account with hierarchical namespace enabled) for big data analytics.

## Features

- **Hierarchical Namespace**: Optimized for big data analytics workloads
- **Analytics Integration**: Seamless integration with Azure Synapse, Databricks, and HDInsight
- **Security**: Blob-level security and ACLs for fine-grained access control
- **Versioning**: Blob versioning and change feed support
- **CORS Support**: Web application integration with CORS configuration
- **SFTP Capability**: Secure file transfer protocol support
- **Lifecycle Management**: Automated data lifecycle management policies
- **Monitoring**: Optional diagnostic settings for comprehensive monitoring

## Usage

```hcl
module "data_lake" {
  source = "../../module/azure/data-lake"

  # Basic Configuration
  storage_account_name = "datalakeexample"
  resource_group_name  = "rg-example"
  location            = "East US"
  account_tier        = "Standard"
  account_replication_type = "LRS"
  account_kind        = "StorageV2"
  access_tier         = "Hot"

  # Data Lake Configuration
  is_hns_enabled = true  # Required for Data Lake Storage Gen2

  # Security Configuration
  public_network_access_enabled = false
  versioning_enabled           = true
  change_feed_enabled          = true

  # Blob Configuration
  blob_retention_days = 30
  blob_delete_retention_days = 7

  # CORS Configuration
  cors_rules = [
    {
      allowed_headers    = ["*"]
      allowed_methods    = ["GET", "POST", "PUT", "DELETE"]
      allowed_origins    = ["https://example.com"]
      exposed_headers    = ["*"]
      max_age_in_seconds = 200
    }
  ]

  # SFTP Configuration
  sftp_enabled = true

  # Containers
  containers = [
    {
      name        = "raw-data"
      access_type = "private"
    },
    {
      name        = "processed-data"
      access_type = "private"
    }
  ]

  # Lifecycle Management
  lifecycle_rules = [
    {
      name    = "archive_old_data"
      enabled = true
      filters = {
        prefix_match = ["raw-data/"]
        blob_types   = ["blockBlob"]
      }
      actions = {
        base_blob = {
          tier_to_cool_after_days_since_modification_greater_than    = 30
          tier_to_archive_after_days_since_modification_greater_than = 90
          delete_after_days_since_modification_greater_than          = 2555
        }
      }
    }
  ]

  tags = {
    Environment = "Production"
    Purpose     = "Data Lake"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| storage_account_name | Storage account name | string | yes |
| resource_group_name | Resource group name | string | yes |
| location | Azure region | string | yes |
| account_tier | Tier (Standard or Premium) | string | no |
| account_replication_type | Replication type | string | no |
| account_kind | Kind (StorageV2) | string | no |
| access_tier | Access tier (Hot or Cool) | string | no |
| is_hns_enabled | Hierarchical namespace enabled (true for Data Lake) | bool | no |
| public_network_access_enabled | Enable public network access | bool | no |
| versioning_enabled | Enable versioning | bool | no |
| change_feed_enabled | Enable change feed | bool | no |
| blob_retention_days | Blob retention days | number | no |
| blob_delete_retention_days | Blob delete retention days | number | no |
| cors_rules | CORS rules configuration | list(object) | no |
| sftp_enabled | Enable SFTP | bool | no |
| containers | List of containers to create | list(object) | no |
| lifecycle_rules | Lifecycle management rules | list(object) | no |
| enable_diagnostics | Enable diagnostic settings | bool | no |
| log_analytics_workspace_id | Log Analytics workspace ID | string | no |
| tags | Tags to apply | map(string) | no |

## Outputs

| Name | Description |
|------|-------------|
| storage_account_id | ID of the storage account |
| storage_account_name | Name of the storage account |
| primary_access_key | Primary access key (sensitive) |
| primary_connection_string | Connection string (sensitive) |
| primary_blob_endpoint | Blob endpoint |
| container_ids | Container IDs created |

## Examples

### Basic Data Lake

```hcl
module "basic_data_lake" {
  source = "../../module/azure/data-lake"

  storage_account_name = "datalake-basic"
  resource_group_name  = "rg-example"
  location            = "East US"
  is_hns_enabled      = true
}
```

### Data Lake with Analytics Integration

```hcl
module "analytics_data_lake" {
  source = "../../module/azure/data-lake"

  storage_account_name = "datalake-analytics"
  resource_group_name  = "rg-example"
  location            = "East US"
  is_hns_enabled      = true

  containers = [
    {
      name        = "bronze"
      access_type = "private"
    },
    {
      name        = "silver"
      access_type = "private"
    },
    {
      name        = "gold"
      access_type = "private"
    }
  ]

  lifecycle_rules = [
    {
      name    = "bronze_to_cool"
      enabled = true
      filters = {
        prefix_match = ["bronze/"]
        blob_types   = ["blockBlob"]
      }
      actions = {
        base_blob = {
          tier_to_cool_after_days_since_modification_greater_than = 30
        }
      }
    }
  ]
}
```

### Secure Data Lake

```hcl
module "secure_data_lake" {
  source = "../../module/azure/data-lake"

  storage_account_name = "datalake-secure"
  resource_group_name  = "rg-example"
  location            = "East US"
  is_hns_enabled      = true

  public_network_access_enabled = false
  versioning_enabled           = true
  change_feed_enabled          = true

  sftp_enabled = true

  cors_rules = [
    {
      allowed_headers    = ["*"]
      allowed_methods    = ["GET", "POST"]
      allowed_origins    = ["https://app.example.com"]
      exposed_headers    = ["*"]
      max_age_in_seconds = 3600
    }
  ]
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- Hierarchical namespace (`is_hns_enabled = true`) is required for Data Lake Storage Gen2
- The module creates StorageV2 accounts optimized for analytics workloads
- CORS configuration enables web application integration
- SFTP support provides secure file transfer capabilities
- Lifecycle management policies help optimize storage costs
- Integration with Azure analytics services provides powerful data processing capabilities
