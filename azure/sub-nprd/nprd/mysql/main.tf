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
  }
}
data "azurerm_storage_account" "sa" {
  name                = "nprdsalog"
  resource_group_name = "rg-nprd"
}
# Data source for current Azure client configuration
data "azurerm_client_config" "current" {}
data "azurerm_resource_group" "nprd_rg" {
  name = "rg-nprd"
}
# Data source to get the subnet for MySQL delegation
data "azurerm_subnet" "mysql_subnet" {
  name                 = "subnet-mysql"
  virtual_network_name = "vnet-nprd"
  resource_group_name  = data.azurerm_resource_group.nprd_rg.name
}

# when deployed with VNet injection (delegated subnet)

# Data source to get the VNet ID
data "azurerm_virtual_network" "main" {
  name                = "vnet-nprd"
  resource_group_name = "rg-nprd"
}

# Data source to get the MySQL DNS zone from connectivity subscription
data "azurerm_private_dns_zone" "mysql_shared" {
  provider            = azurerm.connectivity
  name                = "privatelink.mysql.database.azure.com"
  resource_group_name = "rg-nprod"  # DNS zone created in connectivity subscription but in nprd resource group
}

# Data source to get Key Vault
data "azurerm_key_vault" "nprod_kv" {
  name                = "kv-nprod"
  resource_group_name = "rg-nprd"
}

# Data source to get MySQL admin password from Key Vault
data "azurerm_key_vault_secret" "mysql_admin_password" {
  name         = "mysql-admin-password"
  key_vault_id = data.azurerm_key_vault.nprod_kv.id
}



# MySQL Flexible Server
module "nprod_mysql" {
  source = "../../../../module/azure/mysql-flexible"
  
  name                = "mysql-nprd-1"
  location            = "UAE North"
  resource_group_name = "rg-nprd"
  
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
  availability_zone          = "2"      # Primary in zone 1
  standby_availability_zone  = "1"      # Standby in zone 2 for zone redundancy
  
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
  
  # Enable MySQL Diagnostics
  enable_mysql_diagnostics = true
  enable_mysql_metrics = true
  storage_account_id = data.azurerm_storage_account.sa.id
  
  tags = local.tags
}
