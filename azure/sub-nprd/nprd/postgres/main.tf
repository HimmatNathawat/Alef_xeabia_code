
locals {
  tags = {
    Purpose     = "nonprod-database"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "postgres-database"
    ModifiedBy  = "OpenTofu"
  }
}


# Data source to get the subnet for PostgreSQL delegation
data "azurerm_subnet" "postgres_subnet" {
  name                 = "subnet-postgres"
  virtual_network_name = "vnet-nprd"
  resource_group_name  = "rg-nprd"
}

# Data source to get the VNet ID
data "azurerm_virtual_network" "main" {
  name                = "vnet-nprd"
  resource_group_name = "rg-nprd"
}

# Data source to get the PostgreSQL DNS zone from connectivity subscription
data "azurerm_private_dns_zone" "postgres_shared" {
  provider            =  azurerm.connectivity
  name                = "privatelink.postgres.database.azure.com"
  resource_group_name = "rg-nprod"  # DNS zone created in connectivity subscription
}

# Data source to get Key Vault
data "azurerm_key_vault" "nprod_kv" {
  name                = "kv-nprod"
  resource_group_name = "rg-nprd"
}

# Data source to get PostgreSQL admin password from Key Vault
data "azurerm_key_vault_secret" "postgres_admin_password" {
  name         = "postgres-admin-password"
  key_vault_id = data.azurerm_key_vault.nprod_kv.id
}

# Data source to get Log Analytics workspace for diagnostics
data "azurerm_resource_group" "rg_monitoring" {
  provider = azurerm.connectivity
  name     = "rg-monitoring"
}

data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.connectivity
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}
data "azurerm_resource_group" "nprd_rg" {
  name = "rg-nprd"
}
data "azurerm_storage_account" "sa" {
  name                = "nprdsalog"
  resource_group_name = data.azurerm_resource_group.nprd_rg.name
}

# PostgreSQL Flexible Server
module "nprod_postgres" {
  source = "../../../../module/azure/postgres-flexible"
  
  name                = "nprd-postgres-1"
  location            = "UAE North"
  resource_group_name = "rg-nprd"
  
  # PostgreSQL Configuration per specifications
  postgres_version = "14"
  sku_name        = "MO_Standard_E4ds_v5"  # Standard, 4 vCores, 16 GB RAM
  
  # Creation Mode - Use Default mode
  create_mode = "Default"
  
  # Administrator Configuration - Local authentication only
  azure_ad_auth_enabled = false
  
  # Local administrator
  administrator_login    = "postgresadmin"
  administrator_password = data.azurerm_key_vault_secret.postgres_admin_password.value
  
  # Storage Configuration per specifications
  storage_size_gb      = 512             # 512 GB Storage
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
  availability_zone          = "1"  
  standby_availability_zone   = "2"       
  
  # Maintenance Window
  maintenance_window = {
    day_of_week  = 0  # Sunday
    start_hour   = 2  # 2 AM
    start_minute = 0
  }
  
  # PostgreSQL Configurations for optimal performance (default configuration)
  postgres_configurations = {
    # Default configurations - can be customized as needed
    "shared_preload_libraries" = "pg_cron,pg_stat_statements"
    "log_statement"            = "all"
    "log_min_duration_statement" = "1000"  # Log queries taking more than 1 second
  }
  
  # No firewall rules (private only)
  firewall_rules = {}
  
  tags = local.tags
}

# Diagnostic Settings for PostgreSQL Flexible Server
resource "azurerm_monitor_diagnostic_setting" "postgres_diag" {
  name               = "${module.nprod_postgres.postgres_server_name}-diag"
  target_resource_id = module.nprod_postgres.postgres_server_id

  storage_account_id = data.azurerm_storage_account.sa.id

  # -------------------------------
  # Logs (All Categories)
  # -------------------------------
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

# Note: PostgreSQL Flexible Server with VNet injection (delegated subnet) is already private
# and does not require a separate private endpoint. The server is accessible only from
# within the VNet through the delegated subnet.
