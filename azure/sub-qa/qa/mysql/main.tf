locals {
  tags = {
    Purpose     = "nonprod-database"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "mysql-database"
    ModifiedBy  = "OpenTofu"
    Cost_Center  = "QA001"
  }
}


# MySQL Flexible Server
module "qa_mysql" {
  source = "../../../../module/azure/mysql-flexible"
  
  name                = "mysql-qa-schools"
  location            = "UAE North"
  resource_group_name = "rg-qa"
  
  # MySQL Configuration per specifications
  mysql_version = "8.0.21"
  sku_name     = "GP_Standard_D4ds_v4"  # General Purpose, 4 vCores
  
  # Creation Mode - Use Default mode with Azure AD as primary authentication
  create_mode = "Default"
  
  # Administrator Configuration - Secure password from Key Vault
  administrator_login    = "mysqladmin"
  administrator_password = data.azurerm_key_vault_secret.mysql_admin_password.value
  # Note: Password is securely stored in Key Vault and retrieved during deployment  
  
  # Storage Configuration per specifications
  storage_size_gb      = 200             # 20 GB Storage
  auto_grow_enabled    = true            # Enable auto-grow
  io_scaling_enabled   = true            # Enable IO scaling for 20M IOPS
 # iops                = 20000            # 20 million Paid IO (approximate)
  
  # Backup Configuration per specifications  
  backup_retention_days        = 7       # Standard retention
  geo_redundant_backup_enabled = false   # LRS backup (not GRS)
  
  # Network Configuration - Private from start
  delegated_subnet_id           = data.azurerm_subnet.mysql_subnet.id
  virtual_network_id            = data.azurerm_virtual_network.main.id
  external_private_dns_zone_id  = data.azurerm_private_dns_zone.mysql_shared.id
  
  # High Availability Configuration per specifications
  high_availability_enabled   = true     # HA enabled with zone redundancy
  availability_zone          = "1"      # Primary in zone 1
  standby_availability_zone  = "2"      # Standby in zone 2 for zone redundancy
  
  # Authentication Configuration per specifications
  azure_ad_auth_enabled    = false        # Azure AD only
  
  # MySQL Configurations for optimal performance
  mysql_configurations = {
    "innodb_buffer_pool_size"    = "10737418240"  # 10GB (75% of 16GB RAM for D4ds_v4)
    "slow_query_log"             = "ON"           # Enable slow query logging
    "log_queries_not_using_indexes" = "ON"        # Log queries not using indexes
    "innodb_file_per_table"      = "ON"           # One file per table
  }
  
  # No firewall rules (private only)
  firewall_rules = {}
  
  # Diagnostic Settings
  enable_mysql_diagnostics   = true
  storage_account_id         = data.azurerm_storage_account.salogqa.id
  enable_mysql_metrics       = false  # Disable metrics to avoid deprecated metric block warning

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    cpu_critical = { enabled = true, threshold = 90, severity = 0 }
    cpu_high = { enabled = true, threshold = 80, severity = 2 }
    memory_critical = { enabled = true, threshold = 95, severity = 0 }
    memory_high = { enabled = true, threshold = 85, severity = 2 }
    storage_critical = { enabled = true, threshold = 90, severity = 0 }
    storage_warning = { enabled = true, threshold = 80, severity = 2 }
    connection_limit = { enabled = true, threshold = 90, severity = 0 }
    connection_high = { enabled = true, threshold = 80, severity = 2 }
    iops_high = { enabled = true, threshold = 80, severity = 2 }
    deadlocks = { enabled = true, threshold = 10, severity = 1 }
    slow_queries = { enabled = true, threshold = 100, severity = 2 }
    replication_lag = { enabled = true, threshold = 30, severity = 0 }
  }
  
  tags = local.tags
}

# MySQL Flexible Server Replica
module "qa_mysql_replica" {
  source = "../../../../module/azure/mysql-flexible"
  
  name                = "mysql-qa-schools-replica"
  location            = "UAE North"
  resource_group_name = "rg-qa"
  
  # MySQL Configuration - same as primary
  mysql_version = "8.0.21"
  sku_name     = "GP_Standard_D4ds_v4"  # Same SKU as primary
  
  # Creation Mode - Replica mode
  create_mode      = "Replica"
  source_server_id = module.qa_mysql.mysql_server_id
  
  # Administrator Configuration - same as primary
  administrator_login    = "mysqladmin"
  administrator_password = data.azurerm_key_vault_secret.mysql_admin_password.value
  
  # Storage Configuration - same as primary
  storage_size_gb      = 200             # Same storage size
  auto_grow_enabled    = true            # Enable auto-grow
  io_scaling_enabled   = true            # Enable IO scaling
  
  # Backup Configuration - same as primary
  backup_retention_days        = 7       # Same retention
  geo_redundant_backup_enabled = false   # LRS backup
  
  # Network Configuration - same as primary
  delegated_subnet_id           = data.azurerm_subnet.mysql_subnet.id
  virtual_network_id            = data.azurerm_virtual_network.main.id
  external_private_dns_zone_id  = data.azurerm_private_dns_zone.mysql_shared.id
  
  # High Availability Configuration - replica doesn't need HA
  high_availability_enabled   = false    # Replicas don't support HA
  
  # Authentication Configuration - same as primary
  azure_ad_auth_enabled    = false        # Azure AD only
  
  # MySQL Configurations - same as primary for consistency
  mysql_configurations = {
    "innodb_buffer_pool_size"    = "10737418240"  # 10GB (75% of 16GB RAM for D4ds_v4)
    "slow_query_log"             = "ON"           # Enable slow query logging
    "log_queries_not_using_indexes" = "ON"        # Log queries not using indexes
    "innodb_file_per_table"      = "ON"           # One file per table
  }
  
  # No firewall rules (private only)
  firewall_rules = {}
  
  # Diagnostic Settings
  enable_mysql_diagnostics   = true
  storage_account_id         = data.azurerm_storage_account.salogqa.id
  enable_mysql_metrics       = false  # Disable metrics to avoid deprecated metric block warning

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    cpu_critical = { enabled = true, threshold = 90, severity = 0 }
    cpu_high = { enabled = true, threshold = 80, severity = 2 }
    memory_critical = { enabled = true, threshold = 95, severity = 0 }
    memory_high = { enabled = true, threshold = 85, severity = 2 }
    storage_critical = { enabled = true, threshold = 90, severity = 0 }
    storage_warning = { enabled = true, threshold = 80, severity = 2 }
    connection_limit = { enabled = true, threshold = 90, severity = 0 }
    connection_high = { enabled = true, threshold = 80, severity = 2 }
    iops_high = { enabled = true, threshold = 80, severity = 2 }
    deadlocks = { enabled = true, threshold = 10, severity = 1 }
    slow_queries = { enabled = true, threshold = 100, severity = 2 }
    replication_lag = { enabled = true, threshold = 30, severity = 0 }
  }
  
  tags = local.tags
}
