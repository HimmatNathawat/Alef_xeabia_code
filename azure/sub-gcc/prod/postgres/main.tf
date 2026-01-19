
locals {
  tags = {
    Purpose     = "GCC-database"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    Component   = "postgres-database"
    ModifiedBy  = "OpenTofu"
  }
}
 
# ────────────────────────────────────────────────────────────────
# PRIMARY POSTGRESQL FLEXIBLE SERVER (WRITER + HIGH AVAILABILITY)
# Ensures zone-redundant setup for production workloads
# ────────────────────────────────────────────────────────────────
module "gcc_postgres_primary" {
  source = "../../../../module/azure/postgres-flexible"

  name                = "gcc-psql-database"   # Primary DB Server Name
  location            = "UAE North"                   # Azure Region
  resource_group_name = "rg-gcc"                 # Production Resource Group

  # PostgreSQL compute configuration (4 vCores, 16GB RAM)
  postgres_version = "14"
  sku_name = "GP_Standard_D4ds_v4"


  create_mode = "Default"                          # Default mode for new primary server

  # Local admin authentication for secure DB access
  azure_ad_auth_enabled = false
  administrator_login    = "postgresadmin"
  administrator_password = data.azurerm_key_vault_secret.postgres_admin_password.value

  # Storage settings optimized for production DB performance
  storage_size_gb      = 256                          # Allocated storage
  auto_grow_enabled    = true                         # Auto expansion enabled
  iops                 = null                         # Default IOPS

  # Backup settings for point-in-time restore (PITR)
  backup_retention_days        = 7                    # 7-day backup retention
  geo_redundant_backup_enabled = false                # LRS backup (local)

  # Private network-only connectivity for secure access
  delegated_subnet_id            = data.azurerm_subnet.postgres_subnet.id
  private_dns_zone_id            = data.azurerm_private_dns_zone.postgres_shared.id
  public_network_access_enabled  = false              # Strictly private

  # High availability across zones for 99.99% uptime
  high_availability_enabled     = true
  high_availability_mode        = "ZoneRedundant"     # Cross-zone failover
  availability_zone             = "1"                 # Primary zone
  standby_availability_zone     = "2"                 # Replica zone

  # Weekly maintenance window for patching
  maintenance_window = {
    day_of_week  = 0                                  # Sunday
    start_hour   = 2                                  # 2 AM local
    start_minute = 0
  }

  # Recommended PostgreSQL performance enhancements
  postgres_configurations = {
    "shared_preload_libraries"     = "pg_stat_statements"
    "log_statement"                = "all"
    "log_min_duration_statement"   = "1000"
    "connection_throttle.enable"   = "on"
  }

  firewall_rules = {}                                  # No public network exposure

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    cpu_critical = { enabled = true, threshold = 90, severity = 0 }
    cpu_high = { enabled = true, threshold = 80, severity = 2 }
    memory_critical = { enabled = true, threshold = 95, severity = 1 }
    memory_high = { enabled = true, threshold = 85, severity = 2 }
    storage_critical = { enabled = true, threshold = 90, severity = 1 }
    storage_warning = { enabled = true, threshold = 80, severity = 2 }
    connection_limit = { enabled = true, threshold = 90, severity = 1 }
    server_down = { enabled = true, threshold = 1, severity = 1 }
    iops_high = { enabled = true, threshold = 80, severity = 2 }
    failed_connections = { enabled = true, threshold = 10, severity = 1 }
    long_running_queries = { enabled = true, threshold = 100, severity = 2 }
    replication_lag = { enabled = true, threshold = 30, severity = 1 }
  }

  tags = local.tags                                    # Apply global tags
}


# ────────────────────────────────────────────────────────────────
# Read REPLICA (ASYNCHRONOUS, FOR READ SCALING)
# Provides read scaling and offloads queries from the primary server; not used for automatic failover or HA
# ────────────────────────────────────────────────────────────────
module "gcc_postgres_ha_replica" {
  source = "../../../../module/azure/postgres-flexible"

  name                = "gcc-psql-database-replica"  # HA Replica Name
  location            = "UAE North"
  resource_group_name = "rg-gcc"

  # Same compute as primary to ensure seamless failover
  postgres_version = "14"
  sku_name = "GP_Standard_D4ds_v4"


  # Replica mode creation linked to primary server
  create_mode      = "Replica"
  source_server_id = module.gcc_postgres_primary.postgres_server_id

  # Same local admin credentials as primary
  administrator_login    = "postgresadmin"
  administrator_password = data.azurerm_key_vault_secret.postgres_admin_password.value

  availability_zone = "2"                              # HA Zone

  # Same storage and backup settings as primary server
  storage_size_gb      = 256
  auto_grow_enabled    = true
  iops                 = null
  backup_retention_days        = 7
  geo_redundant_backup_enabled = false

  # Same VNet integration to ensure private data access
  delegated_subnet_id            = data.azurerm_subnet.postgres_subnet.id
  private_dns_zone_id            = data.azurerm_private_dns_zone.postgres_shared.id
  public_network_access_enabled  = false

  # HA replica does NOT require its own HA
  high_availability_enabled = false

  # Same maintenance window as primary
  maintenance_window = {
    day_of_week  = 0
    start_hour   = 2
    start_minute = 0
  }

  # PostgreSQL configs remain identical for consistency
  postgres_configurations = {
    "shared_preload_libraries"     = "pg_stat_statements"
    "log_statement"                = "all"
    "log_min_duration_statement"   = "1000"
    "connection_throttle.enable"   = "on"
  }

  firewall_rules = {}

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    cpu_critical = { enabled = true, threshold = 90, severity = 0 }
    cpu_high = { enabled = true, threshold = 80, severity = 2 }
    memory_critical = { enabled = true, threshold = 95, severity = 1 }
    memory_high = { enabled = true, threshold = 85, severity = 2 }
    storage_critical = { enabled = true, threshold = 90, severity = 1 }
    storage_warning = { enabled = true, threshold = 80, severity = 2 }
    connection_limit = { enabled = true, threshold = 90, severity = 1 }
    server_down = { enabled = true, threshold = 1, severity = 1 }
    iops_high = { enabled = true, threshold = 80, severity = 2 }
    failed_connections = { enabled = true, threshold = 10, severity = 1 }
    long_running_queries = { enabled = true, threshold = 100, severity = 2 }
    replication_lag = { enabled = true, threshold = 30, severity = 1 }
  }

  tags = local.tags
}
