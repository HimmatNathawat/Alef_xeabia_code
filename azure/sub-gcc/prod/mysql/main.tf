locals {
  # ---------------------------------------------------------------------
  # Global Tags applied to all DB resources (For Governance & Cost Mgmt)
  # ---------------------------------------------------------------------
  tags = {
    Purpose     = "prod-database"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "mysql-database"
    ModifiedBy  = "OpenTofu"
    Cost_Center = "QA001"
  }
}

# ======================================================================
# 1️ PRIMARY MYSQL FLEXIBLE SERVER (WRITER + HIGH AVAILABILITY)
# ======================================================================
# - Acts as the Writer (Primary)
# - HA enabled across two zones (Zone 1 → Zone 2)
# - Deployed in delegated subnet (Private DB Server)
# - No Public Access   (Private DNS Integrated) 
# - Production-grade performance: GP Standard, Auto-grow enabled
# ======================================================================
module "gcc_mysql_primary" {
  source = "../../../../module/azure/mysql-flexible"

  name                = "gcc-mysql-schools" # Production Writer Node
  location            = "UAE North"
  resource_group_name = "rg-gcc"

  # ---------------------- Database Engine Settings ----------------------
  mysql_version = "8.0.21"
  sku_name      = "GP_Standard_D4ds_v4" # vCore + Memory optimized

  create_mode = "Default" # Primary creation mode

  # ------------------------ Authentication (Secure) ---------------------
  administrator_login    = "mysqladmin"
  administrator_password = data.azurerm_key_vault_secret.mysql_admin_password.value
  # Password securely stored in Key Vault → No plaintext exposure

  # ------------------------ Monitoring & Diagnostics --------------------
  storage_account_id   = data.azurerm_storage_account.sa.id
  enable_mysql_metrics = false

  # ------------------------ Storage Configuration -----------------------
  storage_size_gb    = 200  # 200GB Storage
  auto_grow_enabled  = true # Auto expand on demand
  io_scaling_enabled = true # IO scaling enabled

  # ------------------------ Backup & Recovery ---------------------------
  backup_retention_days        = 7     # Standard backup window
  geo_redundant_backup_enabled = false # LRS (cost optimized)

  # ------------------------ Network Setup (Private Only) ----------------
  delegated_subnet_id          = data.azurerm_subnet.mysql_subnet.id
  virtual_network_id           = data.azurerm_virtual_network.main.id
  external_private_dns_zone_id = data.azurerm_private_dns_zone.mysql_shared.id
  # No Public Endpoint → Fully isolated DB

  # ------------------------ High Availability (HA) ----------------------
  high_availability_enabled = true # Zone redundant HA enabled
  availability_zone         = "1"  # Primary in Zone 1
  standby_availability_zone = "2"  # Standby in Zone 2

  # ------------------------ Authentication Mode -------------------------
  azure_ad_auth_enabled = false # Local MySQL Authentication

  # ------------------------ DB Configuration Tune-ups -------------------
  mysql_configurations = {
    "innodb_buffer_pool_size"       = "10737418240" # 10GB buffer pool
    "slow_query_log"                = "ON"          # Enable slow log
    "log_queries_not_using_indexes" = "ON"          # Query monitoring
    "innodb_file_per_table"         = "ON"          # Storage optimization
  }

  # ------------------------ Firewall (Disabled → Private Only) ----------
  firewall_rules = {}

  # Diagnostic Settings
  enable_mysql_diagnostics   = true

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

# ======================================================================
# 2️ REPLICA 1 (READER)
# ======================================================================
# - Asynchronous Read Replica for analytics/reporting
# - Used for load distribution & read scalability
# - Same configuration as primary (without HA)
# ======================================================================
module "gcc_mysql_replica_1" {
  source = "../../../../module/azure/mysql-flexible"

  name                = "gcc-mysql-schools-replica-1"
  location            = "UAE North"
  resource_group_name = "rg-gcc"

  mysql_version = "8.0.21"
  sku_name      = "GP_Standard_D4ds_v4"

  create_mode      = "Replica" # Read replica mode
  source_server_id = module.gcc_mysql_primary.mysql_server_id

  administrator_login    = "mysqladmin"
  administrator_password = data.azurerm_key_vault_secret.mysql_admin_password.value

  storage_account_id   = data.azurerm_storage_account.sa.id
  enable_mysql_metrics = false

  storage_size_gb    = 200
  auto_grow_enabled  = true
  io_scaling_enabled = true

  backup_retention_days        = 7
  geo_redundant_backup_enabled = false

  delegated_subnet_id          = data.azurerm_subnet.mysql_subnet.id
  virtual_network_id           = data.azurerm_virtual_network.main.id
  external_private_dns_zone_id = data.azurerm_private_dns_zone.mysql_shared.id

  high_availability_enabled = false # Replicas do NOT support HA

  azure_ad_auth_enabled = false

  mysql_configurations = {
    "innodb_buffer_pool_size"       = "10737418240"
    "slow_query_log"                = "ON"
    "log_queries_not_using_indexes" = "ON"
    "innodb_file_per_table"         = "ON"
  }

  firewall_rules = {}

  # Diagnostic Settings
  enable_mysql_diagnostics   = true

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

# ======================================================================
# 3️ REPLICA 2 (READER)
# ======================================================================
# - Second Read Replica for additional read scalability
# - Ensures multi-AZ read capability
# - Same configuration as replica 1
# ======================================================================
module "gcc_mysql_replica_2" {
  source = "../../../../module/azure/mysql-flexible"

  name                = "gcc-mysql-schools-replica-2"
  location            = "UAE North"
  resource_group_name = "rg-gcc"

  mysql_version = "8.0.21"
  sku_name      = "GP_Standard_D4ds_v4"

  create_mode      = "Replica"
  source_server_id = module.gcc_mysql_primary.mysql_server_id

  administrator_login    = "mysqladmin"
  administrator_password = data.azurerm_key_vault_secret.mysql_admin_password.value

  storage_account_id   = data.azurerm_storage_account.sa.id
  enable_mysql_metrics = false

  storage_size_gb    = 200
  auto_grow_enabled  = true
  io_scaling_enabled = true

  backup_retention_days        = 7
  geo_redundant_backup_enabled = false

  delegated_subnet_id          = data.azurerm_subnet.mysql_subnet.id
  virtual_network_id           = data.azurerm_virtual_network.main.id
  external_private_dns_zone_id = data.azurerm_private_dns_zone.mysql_shared.id

  high_availability_enabled = false
  azure_ad_auth_enabled     = false

  mysql_configurations = {
    "innodb_buffer_pool_size"       = "10737418240"
    "slow_query_log"                = "ON"
    "log_queries_not_using_indexes" = "ON"
    "innodb_file_per_table"         = "ON"
  }

  firewall_rules = {}

  # Diagnostic Settings
  enable_mysql_diagnostics   = true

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
