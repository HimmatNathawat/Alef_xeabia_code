# MySQL Flexible Server Module Variables
variable "storage_account_id" {
  description = "ID of the storage account"
  type        = string
  default     = null
}
variable "name" {
  description = "Name of the MySQL Flexible Server"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name for the MySQL server"
  type        = string
}

variable "location" {
  description = "Azure region for the MySQL server"
  type        = string
}

variable "mysql_version" {
  description = "MySQL version"
  type        = string
  default     = "8.0"
  validation {
    condition     = contains(["5.7", "8.0", "8.0.21"], var.mysql_version)
    error_message = "MySQL version must be either '5.7' or '8.0'."
  }
}

variable "sku_name" {
  description = "SKU name for the MySQL server"
  type        = string
  default     = "GP_Standard_D2ds_v4"
}

variable "storage_size_gb" {
  description = "Storage size in GB"
  type        = number
  default     = 20
}

variable "auto_grow_enabled" {
  description = "Enable automatic storage growth"
  type        = bool
  default     = true
}

variable "io_scaling_enabled" {
  description = "Enable IO scaling"
  type        = bool
  default     = false
}

variable "iops" {
  description = "Number of IOPS"
  type        = number
  default     = null
}

variable "backup_retention_days" {
  description = "Backup retention period in days"
  type        = number
  default     = 7
}

variable "geo_redundant_backup_enabled" {
  description = "Enable geo-redundant backup"
  type        = bool
  default     = false
}

variable "delegated_subnet_id" {
  description = "Subnet ID for private endpoint delegation"
  type        = string
  default     = null
}

variable "virtual_network_id" {
  description = "Virtual Network ID for DNS zone linking"
  type        = string
  default     = null
}

variable "private_dns_zone_id" {
  description = "Private DNS zone ID for MySQL (deprecated - use external_private_dns_zone_id)"
  type        = string
  default     = null
}

variable "external_private_dns_zone_id" {
  description = "External private DNS zone ID for MySQL (from connectivity subscription)"
  type        = string
  default     = null
}

variable "high_availability_enabled" {
  description = "Enable high availability"
  type        = bool
  default     = false
}

variable "standby_availability_zone" {
  description = "Standby availability zone for HA"
  type        = string
  default     = null
}

variable "availability_zone" {
  description = "Availability zone for the primary server"
  type        = string
  default     = null
}

variable "azure_ad_auth_enabled" {
  description = "Enable Azure AD authentication"
  type        = bool
  default     = true
}

variable "azure_ad_admin_login" {
  description = "Azure AD admin login name"
  type        = string
  default     = "mysql-ad-admin"
}

variable "azure_ad_admin_object_id" {
  description = "Azure AD admin object ID"
  type        = string
  default     = null
}

variable "azure_ad_admin_tenant_id" {
  description = "Azure AD tenant ID"
  type        = string
  default     = null
}

variable "additional_azure_ad_admins" {
  description = "Additional Azure AD administrators for the MySQL server"
  type = map(object({
    login     = string
    object_id = string
    tenant_id = string
  }))
  default = {}
}

variable "firewall_rules" {
  description = "Firewall rules for the MySQL server"
  type = map(object({
    start_ip = string
    end_ip   = string
  }))
  default = {}
}

variable "mysql_configurations" {
  description = "MySQL server configurations"
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tags to apply to the MySQL server"
  type        = map(string)
  default     = {}
}

variable "user_assigned_identity_id" {
  description = "The ID of the User Assigned Managed Identity for Azure AD authentication"
  type        = string
  default     = null
}

variable "administrator_login" {
  description = "The administrator login name for the MySQL server (required even with Azure AD auth)"
  type        = string
  default     = "mysqladmin"
}

variable "administrator_password" {
  description = "The administrator password for the MySQL server (required even with Azure AD auth)"
  type        = string
  default     = null
  sensitive   = true
}

variable "create_mode" {
  description = "The creation mode for MySQL server. Use 'Replica' for Azure AD-only authentication"
  type        = string
  default     = "Default"
  validation {
    condition     = contains(["Default", "Replica", "PointInTimeRestore", "GeoRestore"], var.create_mode)
    error_message = "Create mode must be one of: Default, Replica, PointInTimeRestore, GeoRestore."
  }
}

variable "source_server_id" {
  description = "The ID of the source server for replica mode (required when create_mode = 'Replica')"
  type        = string
  default     = null
}

# Diagnostic Settings
variable "enable_mysql_diagnostics" {
  description = "Enable diagnostic settings for MySQL to Log Analytics"
  type        = bool
  default     = true
}

variable "enable_mysql_metrics" {
  description = "Enable metrics collection for MySQL diagnostics"
  type        = bool
  default     = true
}

variable "mysql_diagnostic_log_categories" {
  description = "List of log categories to enable for MySQL diagnostics"
  type        = list(string)
  default     = [
    "MySqlSlowLogs",
    "MySqlAuditLogs"
  ]
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID for diagnostic settings"
  type        = string
  default     = null
}

# Alert Configuration
variable "enable_alerts" {
  description = "Enable monitoring alerts for MySQL"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for MySQL alerts"
  type = object({
    metric_namespace_override = optional(string)
    cpu_critical = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    cpu_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    memory_critical = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    memory_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    storage_critical = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    storage_warning = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    connection_limit = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    connection_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    iops_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    deadlocks = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    slow_queries = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    replication_lag = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
  })
  default = {}
}