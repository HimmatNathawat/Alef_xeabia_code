# MySQL Flexible Server Module

This module creates an Azure MySQL Flexible Server with comprehensive configuration options, security features, and high availability support.

## Files

### `main.tf`

Contains the main resource definitions:

- **azurerm_mysql_flexible_server**: Creates the MySQL Flexible Server with:
  - Configurable MySQL version
  - Flexible SKU and storage options with auto-grow and IO scaling
  - Backup and retention policies
  - Network configuration (public or private access)
  - Private DNS zone support (creates or uses existing)
  - High availability configuration (Zone redundant)
  - Maintenance window scheduling
  - Managed identity support
  - Configurable parameters
- **azurerm_private_dns_zone**: Creates private DNS zone for MySQL (if not external)
- **azurerm_monitor_diagnostic_setting**: Optional diagnostic settings

Key features:

- Flexible compute and storage scaling with auto-grow
- IO scaling for better performance
- High availability with automatic failover
- Geo-redundant backup support
- Private networking with delegated subnets
- Multiple authentication methods
- Configurable maintenance windows
- Zone redundancy support

### `variables.tf`

Defines comprehensive input variables for:

- **name**: Server name
- **resource_group_name**: Resource group name
- **location**: Azure region
- **mysql_version**: MySQL version (e.g., 8.0.21)
- **sku_name**: SKU name for the server
- **storage_size_gb**: Storage size in GB
- **auto_grow_enabled**: Enable automatic storage growth
- **io_scaling_enabled**: Enable IO scaling
- **iops**: Input/output operations per second
- **backup_retention_days**: Number of days to retain backups
- **geo_redundant_backup_enabled**: Enable geo-redundant backups
- **administrator_login**: Administrator username
- **administrator_password**: Administrator password
- **high_availability_enabled**: Enable high availability
- **public_network_access_enabled**: Enable public network access
- **delegated_subnet_id**: Delegated subnet ID for private access
- **external_private_dns_zone_id**: External private DNS zone ID
- **maintenance_window**: Maintenance window configuration
- **identity_type**: Identity type for managed identity
- **log_analytics_workspace_id**: Log Analytics workspace ID
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **mysql_server_id**: The ID of the MySQL server
- **mysql_server_fqdn**: The FQDN of the server
- **mysql_server_name**: The name of the server
- **mysql_version**: The MySQL version
- **private_dns_zone_id**: The private DNS zone ID
