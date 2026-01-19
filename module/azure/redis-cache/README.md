# Redis Cache Module

This module creates an Azure Redis Cache with configurable SKU, clustering, and diagnostic settings.

## Files

### `main.tf`

Contains the main resource definitions:

- **azurerm_redis_cache**: Creates the Redis cache with:
  - Configurable SKU and capacity
  - Shard count for clustering
  - Replicas per master for high availability
  - Availability zones support
  - Public network access control
  - Redis configuration parameters (maxmemory, policies)
  - Managed identity support
- **azurerm_monitor_diagnostic_setting**: Optional diagnostic settings for monitoring
- Automatic tagging with lifecycle management

Key features:

- Support for Standard, Premium, and Enterprise SKUs
- Clustering support with configurable shard count
- High availability with replicas
- Zone redundancy support
- Configurable memory policies
- SSL/TLS enforcement
- Integration with Log Analytics for diagnostics

### `variable.tf`

Defines input variables:

- **name**: Name of the Redis cache
- **resource_group_name**: Resource group name
- **location**: Azure region
- **sku_name**: SKU name (Basic, Standard, Premium)
- **capacity**: Cache capacity
- **family**: SKU family (C for basic/standard, P for premium)
- **non_ssl_port_enabled**: Enable non-SSL port
- **minimum_tls_version**: Minimum TLS version
- **shard_count**: Number of shards (for clustering)
- **replicas_per_master**: Number of replicas
- **zones**: Availability zones
- **public_network_access_enabled**: Enable public network access
- **maxmemory_reserved**: Reserved memory in MB
- **maxmemory_delta**: Delta memory in MB
- **maxmemory_policy**: Memory eviction policy
- **identity_type**: Identity type (None, SystemAssigned, UserAssigned)
- **log_analytics_workspace_id**: Log Analytics workspace ID
- **tags**: Tags to apply

### `output.tf`

Exports the following values:

- **redis_cache_id**: The ID of the Redis cache
- **redis_cache_name**: The name of the Redis cache
- **redis_cache_hostname**: The hostname
- **redis_cache_port**: The port number
- **redis_cache_ssl_port**: The SSL port
- **redis_cache_primary_access_key**: Primary access key (sensitive)
- **redis_cache_secondary_access_key**: Secondary access key (sensitive)
