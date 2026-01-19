# Log Analytics Workspace Module

This module creates an Azure Log Analytics Workspace for centralized log management and analysis.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_log_analytics_workspace**: Creates the Log Analytics workspace with:
  - Configurable SKU (Free, PerNode, PerGB2018, Standalone, CapacityReservation)
  - Data retention period configuration
  - Daily quota limits
  - Internet ingestion and query settings
- Automatic tagging with timestamp
- Lifecycle management to prevent accidental deletion

Key features:

- Flexible pricing tiers
- Configurable data retention
- Network access controls for ingestion and querying
- Daily data quota limits

### `variables.tf`

Defines input variables:

- **name**: The name of the Log Analytics workspace
- **location**: The Azure region
- **resource_group_name**: The resource group name
- **sku**: SKU for the workspace (Free, PerNode, PerGB2018, etc.)
- **retention_in_days**: Number of days to retain data
- **daily_quota_gb**: Daily data ingestion quota in GB
- **internet_ingestion_enabled**: Enable internet ingestion
- **internet_query_enabled**: Enable internet querying
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **log_analytics_workspace_id**: The ID of the workspace
- **log_analytics_workspace_name**: The name of the workspace
- **workspace_id**: The workspace ID (for API calls)
- **primary_shared_key**: The primary shared key for workspace authentication (sensitive)
