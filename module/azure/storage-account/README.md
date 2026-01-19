# Storage Account Module

This module creates an Azure Storage Account with configurable containers, blob properties, CORS settings, SFTP support, and optional private endpoints.

## Files

### `main.tf`

Contains the main resource definitions:

- **azurerm_storage_account**: Creates the storage account with configurable security settings, replication type, and blob properties
- **azurerm_storage_container**: Creates storage containers based on the provided list (dynamic creation)
- **azurerm_storage_management_policy**: Configures lifecycle management policy for Cool access tier
- **azurerm_monitor_diagnostic_setting**: Optional diagnostic settings for monitoring

Key features:

- Configurable security settings (TLS version, public network access, shared access keys)
- Blob properties including versioning, change feed, and retention policies
- CORS configuration support
- SFTP capability
- Optional private endpoints
- Optional diagnostic settings integration

The module also conditionally creates a private endpoint using the private-endpoint child module.

### `variables.tf`

Defines comprehensive input variables including:

- Storage account configuration: **storage_account_name**, **account_tier**, **account_replication_type**, **account_kind**
- Security settings: **allow_nested_items_to_be_public**, **min_tls_version**, **shared_access_key_enabled**, **public_network_access_enabled**
- Blob properties: **versioning_enabled**, **change_feed_enabled**, **delete_retention_days**, **container_delete_retention_days**
- Container configuration: **container_names**, **container_access_type**
- SFTP: **sftp_enabled**
- CORS settings: **cors_allowed_headers**, **cors_allowed_methods**, **cors_allowed_origins**, **cors_exposed_headers**, **cors_max_age_in_seconds**
- Private endpoint: **create_private_endpoint**, **private_endpoints**, **subnet_id**
- Diagnostic settings: **enable_diagnostic_settings**, **log_analytics_workspace_id**, **diagnostic_setting_name**

### `outputs.tf`

Exports the following values:

- **storage_account_id**: ID of the storage account
- **storage_account_name**: Name of the storage account
- **primary_access_key**: Primary access key (sensitive)
- **primary_connection_string**: Primary connection string (sensitive)
- **primary_blob_endpoint**: Primary blob endpoint
- **primary_dfs_endpoint**: Primary DFS endpoint
- **container_names**: Names of created containers
- **container_ids**: IDs of created containers
- **private_endpoint_ids**: IDs of private endpoints (if created)
- **private_endpoint_fqdns**: FQDNs of private endpoints (if created)
