
locals {
  tags = {
    Purpose     = "postgres-database-nprd-bigdata"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "postgres-database"
    ModifiedBy  = "OpenTofu"
  }
  postgres_configurations = {
    "shared_preload_libraries"    = "pg_stat_statements"
    "log_statement"               = "all"
    "log_min_duration_statement"  = "1000"
    "connection_throttle.enable"  = "on"
  }
}

data "azurerm_resource_group" "rg_monitoring" {
  provider = azurerm.global_shared
  name     = "rg-monitoring"
}

data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

data "azurerm_resource_group" "rg_nprd" {
  name = "rg-bg-nprod"
}

# Data source to get the VNet ID
data "azurerm_virtual_network" "nprd_vnet" {
  name                = "vnet-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

# Data source to get the subnet for PostgreSQL delegation
data "azurerm_subnet" "postgres_subnet" {
  name                 = "subnet-postgres"
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
}

# Data source to get the PostgreSQL DNS zone from connectivity subscription
data "azurerm_private_dns_zone" "postgres_shared" {
  provider            = azurerm.global_shared
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = "rg-nprod" # DNS zone created in connectivity subscription
}

# Data source to get Key Vault
data "azurerm_key_vault" "nprod_kv" {
  name                = "kv-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

# Storage account to receive diagnostics (salogbgnprod)
data "azurerm_storage_account" "salog" {
  name                = "salogbgnprod"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

# Data source to get PostgreSQL admin password from Key Vault
data "azurerm_key_vault_secret" "postgres_admin_password" {
  name         = "postgres-admin-password"
  key_vault_id = data.azurerm_key_vault.nprod_kv.id
}

# PostgreSQL Flexible Server
module "nprod_postgres" {
  source = "../../../../module/azure/postgres-flexible"
  name                = "postgres-bg-nprod"
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
 
  # PostgreSQL Configuration
  postgres_version = "14"
  sku_name         = "GP_Standard_D2ds_v5"   # General Purpose Tier, 2 vCores (D2ds_v5)
 
  # Creation Mode
  create_mode = "Default"
 
  # Authentication
  azure_ad_auth_enabled = false
  administrator_login    = "postgresadmin"
  administrator_password = data.azurerm_key_vault_secret.postgres_admin_password.value
  availability_zone = "1"
  # Storage Configuration
  storage_size_gb      = 64              # 64 GiB (minimum allowed for Flexible Server)
  auto_grow_enabled    = false           # Disable auto-grow as per your config
  iops                 = 0               # Default IOPS
 
  # Backup Configuration
  backup_retention_days        = 7
  geo_redundant_backup_enabled = false   # LRS backup only (no GRS)
 
  # Network Configuration
  delegated_subnet_id            = data.azurerm_subnet.postgres_subnet.id
  private_dns_zone_id            = data.azurerm_private_dns_zone.postgres_shared.id
  public_network_access_enabled  = false
 
  # High Availability
  high_availability_enabled = false       # Disable HA per specification

  # PostgreSQL Configurations from locals
  postgres_configurations = local.postgres_configurations
 
  # Maintenance Window
  maintenance_window = {
    day_of_week  = 0
    start_hour   = 2
    start_minute = 0
  }
 
  firewall_rules = {}
  tags = local.tags
}

# Note: PostgreSQL Flexible Server with VNet injection (delegated subnet) is already private
# and does not require a separate private endpoint. The server is accessible only from
# within the VNet through the delegated subnet.

# ------------------------------------------------------------
# Diagnostic Settings for PostgreSQL Flexible Server
# ------------------------------------------------------------
resource "azurerm_monitor_diagnostic_setting" "postgres_diag" {
  name               = "${module.nprod_postgres.postgres_server_name}-diag"
  target_resource_id = module.nprod_postgres.postgres_server_id
  storage_account_id = data.azurerm_storage_account.salog.id

  enabled_log {
    category = "PostgreSQLLogs"
  }

  # -------------------------------
  # Metrics (All Available)
  # -------------------------------
  enabled_metric {
    category = "AllMetrics"
  }

  depends_on = [
    module.nprod_postgres
  ]
}
