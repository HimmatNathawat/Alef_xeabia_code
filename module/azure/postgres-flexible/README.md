# PostgreSQL Flexible Server Module

This module creates an Azure PostgreSQL Flexible Server with comprehensive configuration options, security features, and high availability support.

## Files

### `main.tf`

Contains the main resource definitions:

- **azurerm_postgresql_flexible_server**: Creates the PostgreSQL Flexible Server with:
  - Configurable PostgreSQL version
  - Flexible SKU and storage options
  - Backup and retention policies
  - Network configuration (public or private access)
  - Private DNS zone support
  - High availability configuration (Zone redundant or Same-zone)
  - Maintenance window scheduling
  - Authentication configuration
  - Performance tuning parameters
- May include firewall rules, diagnostic settings, and other related resources

Key features:

- Flexible compute and storage scaling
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
- **postgres_version**: PostgreSQL version
- **sku_name**: SKU name for the server
- **storage_size_gb**: Storage size in GB
- **auto_grow_enabled**: Enable automatic storage growth
- **backup_retention_days**: Number of days to retain backups
- **geo_redundant_backup_enabled**: Enable geo-redundant backups
- **administrator_login**: Administrator username
- **administrator_password**: Administrator password
- **high_availability_enabled**: Enable high availability
- **high_availability_mode**: HA mode (ZoneRedundant or SameZone)
- **public_network_access_enabled**: Enable public network access
- **delegated_subnet_id**: Delegated subnet ID for private access
- **private_dns_zone_id**: Private DNS zone ID
- **maintenance_window**: Maintenance window configuration
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **postgresql_server_id**: The ID of the PostgreSQL server
- **postgresql_server_fqdn**: The FQDN of the server
- **postgresql_server_name**: The name of the server
- **postgresql_version**: The PostgreSQL version
