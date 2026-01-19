
locals {
  tags = {
    Purpose     = "qa-database"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "QA"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    Component   = "postgres-database"
    ModifiedBy  = "OpenTofu"
  }
}
 




# PostgreSQL Flexible Server
module "qa_postgres" {
  source = "../../../../module/azure/postgres-flexible"
  
  name                = "postgres-qa-alef"
  location            = "UAE North"
  resource_group_name = "rg-qa"
  
  # PostgreSQL Configuration per specifications
  postgres_version = "13"
  sku_name        = "MO_Standard_E2ds_v5"
  
  # Creation Mode - Use Default mode
  create_mode = "Default"
  
  # Administrator Configuration - Local authentication only
  azure_ad_auth_enabled = false
  
  # Local administrator
  administrator_login    = "postgresadmin"
  administrator_password = data.azurerm_key_vault_secret.postgres_admin_password.value
  
  # Storage Configuration per specifications
  storage_size_gb      = 256             # 256 GB Storage
  auto_grow_enabled    = true            # Enable auto-grow
  iops                 = null            # Use default IOPS
  
  # Backup Configuration per specifications  
  backup_retention_days        = 7       # 7 days retention
  geo_redundant_backup_enabled = false   # LRS backup (not GRS)
  
  # Network Configuration - Private from start
  delegated_subnet_id           = data.azurerm_subnet.postgres_subnet.id
  private_dns_zone_id          = data.azurerm_private_dns_zone.postgres_shared.id
  public_network_access_enabled = false  # Disable public access when using VNet injection
  
  # High Availability Configuration per specifications
  high_availability_enabled   = true
  high_availability_mode      = "ZoneRedundant"  # Use SameZone for 99.95% SLA
  availability_zone          = "2"  
  standby_availability_zone   = "1"       
  
  # Maintenance Window
  maintenance_window = {
    day_of_week  = 0  # Sunday
    start_hour   = 2  # 2 AM
    start_minute = 0
  }
  # PostgreSQL Configurations for optimal performance (default configuration)
  postgres_configurations = {
    # Default configurations - can be customized as needed
    "shared_preload_libraries" = "pg_stat_statements"
    "log_statement"            = "all"
    "log_min_duration_statement" = "1000" 
    "connection_throttle.enable"  = "on"
  }
  
  # No firewall rules (private only)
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


# PostgreSQL Flexible Server
module "qa_postgres_unleash" {
  source = "../../../../module/azure/postgres-flexible"
  
  name                = "postgres-unleash-qa"
  location            = "UAE North"
  resource_group_name = "rg-qa"
  
  # PostgreSQL Configuration per specifications
  postgres_version = "13"
  sku_name        = "MO_Standard_E2ds_v5" # reskup, 2 vCores, 8 GB RAM
  
  # Creation Mode - Use Default mode
  create_mode = "Default"
  
  # Administrator Configuration - Local authentication only
  azure_ad_auth_enabled = false
  
  # Local administrator
  administrator_login    = "postgresadmin"
  administrator_password = data.azurerm_key_vault_secret.postgres_admin_password.value
  
  # Storage Configuration per specifications
  storage_size_gb      = 256             # 256 GB Storage
  auto_grow_enabled    = true            # Enable auto-grow
  iops                 = null            # Use default IOPS
  
  # Backup Configuration per specifications  
  backup_retention_days        = 7       # 7 days retention
  geo_redundant_backup_enabled = false   # LRS backup (not GRS)
  
  # Network Configuration - Private from start
  delegated_subnet_id           = data.azurerm_subnet.postgres_subnet.id
  private_dns_zone_id          = data.azurerm_private_dns_zone.postgres_shared.id
  public_network_access_enabled = false  # Disable public access when using VNet injection
  
  # High Availability Configuration per specifications
  high_availability_enabled   = true
  high_availability_mode      = "ZoneRedundant"  # Use SameZone for 99.95% SLA
  availability_zone          = "2"  
  standby_availability_zone   = "1"       
  
  # Maintenance Window
  maintenance_window = {
    day_of_week  = 0  # Sunday
    start_hour   = 2  # 2 AM
    start_minute = 0
  }
  # PostgreSQL Configurations for optimal performance (default configuration)
  postgres_configurations = {
    # Default configurations - can be customized as needed
    "shared_preload_libraries" = "pg_stat_statements"
    "log_statement"            = "all"
    "log_min_duration_statement" = "1000" 
    "connection_throttle.enable"  = "on"
    # Log queries taking more than 1 second
  }
  
  # No firewall rules (private only)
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

# PostgreSQL Flexible Server Replica - Main Database
module "qa_postgres_replica" {
  source = "../../../../module/azure/postgres-flexible"
  
  name                = "postgres-qa-alef-replica"
  location            = "UAE North"
  resource_group_name = "rg-qa"
  
  # PostgreSQL Configuration - same as primary
  postgres_version = "13"
  sku_name        = "MO_Standard_E2ds_v5" # reskup, 2 vCores, 8 GB RAM
  
  # Creation Mode - Replica mode
  create_mode      = "Replica"
  source_server_id = module.qa_postgres.postgres_server_id
  
  # Administrator Configuration - same as primary
  administrator_login    = "postgresadmin"
  administrator_password = data.azurerm_key_vault_secret.postgres_admin_password.value
  availability_zone = "1"
  # Storage Configuration - same as primary
  storage_size_gb      = 256             # Same storage size
  auto_grow_enabled    = true            # Enable auto-grow
  iops                 = null            # Use default IOPS
  
  # Backup Configuration - same as primary
  backup_retention_days        = 7       # Same retention
  geo_redundant_backup_enabled = false   # LRS backup
  
  # Network Configuration - same as primary
  delegated_subnet_id           = data.azurerm_subnet.postgres_subnet.id
  private_dns_zone_id          = data.azurerm_private_dns_zone.postgres_shared.id
  public_network_access_enabled = false  # Disable public access
  
  # High Availability Configuration - replica doesn't need HA
  high_availability_enabled   = false    # Replicas don't support HA
  
  # Maintenance Window - same as primary
  maintenance_window = {
    day_of_week  = 0  # Sunday
    start_hour   = 2  # 2 AM
    start_minute = 0
  }
  
  # PostgreSQL Configurations - same as primary for consistency
  postgres_configurations = {
    "shared_preload_libraries" = "pg_stat_statements"
    "log_statement"            = "all"
    "log_min_duration_statement" = "1000" 
    "connection_throttle.enable"  = "on"
    # Log queries taking more than 1 second
  }
  
  # No firewall rules (private only)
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

# Note: PostgreSQL Flexible Server with VNet injection (delegated subnet) is already private
# and does not require a separate private endpoint. The server is accessible only from
# within the VNet through the delegated subnet.
