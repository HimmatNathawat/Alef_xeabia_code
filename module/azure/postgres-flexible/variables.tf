# PostgreSQL Flexible Server Module Variables

variable "name" {
  description = "The name of the PostgreSQL Flexible Server"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group where the server will be created"
  type        = string
}

variable "location" {
  description = "The Azure region where the server will be created"
  type        = string
}

variable "postgres_version" {
  description = "The PostgreSQL version"
  type        = string
  default     = "13"
  validation {
    condition     = contains(["11", "12", "13", "14", "15", "16"], var.postgres_version)
    error_message = "PostgreSQL version must be one of: 11, 12, 13, 14, 15, 16."
  }
}

variable "sku_name" {
  description = "The SKU name for the PostgreSQL Flexible Server"
  type        = string
  default     = "GP_Standard_D4ds_v4"
}

variable "create_mode" {
  description = "The creation mode for PostgreSQL server"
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

variable "administrator_login" {
  description = "The administrator login name for the PostgreSQL server"
  type        = string
  default     = "postgresadmin"
}

variable "availability_zone" {
  description = "The availability zone for the primary server"
  type        = string
  default     = null
}

variable "administrator_password" {
  description = "The administrator password for the PostgreSQL server"
  type        = string
  default     = null
  sensitive   = true
}

variable "storage_size_gb" {
  description = "The storage size in GB for the PostgreSQL server"
  type        = number
  default     = 32
  validation {
    condition     = var.storage_size_gb >= 32 && var.storage_size_gb <= 16384
    error_message = "Storage size must be between 32 and 16384 GB."
  }
}

variable "auto_grow_enabled" {
  description = "Enable auto grow for storage"
  type        = bool
  default     = true
}

variable "iops" {
  description = "The IOPS for the PostgreSQL server"
  type        = number
  default     = null
}

variable "backup_retention_days" {
  description = "The backup retention days"
  type        = number
  default     = 7
  validation {
    condition     = var.backup_retention_days >= 7 && var.backup_retention_days <= 35
    error_message = "Backup retention must be between 7 and 35 days."
  }
}

variable "geo_redundant_backup_enabled" {
  description = "Enable geo redundant backup"
  type        = bool
  default     = false
}

variable "delegated_subnet_id" {
  description = "The ID of the delegated subnet for the PostgreSQL server"
  type        = string
  default     = null
}

variable "private_dns_zone_id" {
  description = "The ID of the private DNS zone for the PostgreSQL server"
  type        = string
  default     = null
}

variable "public_network_access_enabled" {
  description = "Whether public network access is enabled for the PostgreSQL server"
  type        = bool
  default     = false
}

variable "high_availability_enabled" {
  description = "Enable high availability for the PostgreSQL server"
  type        = bool
  default     = false
}

variable "high_availability_mode" {
  description = "High availability mode: SameZone or ZoneRedundant"
  type        = string
  default     = "SameZone"
  validation {
    condition     = contains(["SameZone", "ZoneRedundant"], var.high_availability_mode)
    error_message = "High availability mode must be either 'SameZone' or 'ZoneRedundant'."
  }
}

variable "standby_availability_zone" {
  description = "The standby availability zone for high availability"
  type        = string
  default     = null
}

variable "maintenance_window" {
  description = "The maintenance window configuration"
  type = object({
    day_of_week  = number
    start_hour   = number
    start_minute = number
  })
  default = {
    day_of_week  = 0  # Sunday
    start_hour   = 2  # 2 AM
    start_minute = 0
  }
}

variable "postgres_configurations" {
  description = "PostgreSQL configuration parameters"
  type        = map(string)
  default     = {}
}

variable "firewall_rules" {
  description = "Firewall rules for the PostgreSQL server"
  type = map(object({
    start_ip_address = string
    end_ip_address   = string
  }))
  default = {}
}

# Azure AD authentication variables
variable "azure_ad_auth_enabled" {
  description = "Enable Azure AD authentication for PostgreSQL"
  type        = bool
  default     = false
}

variable "azure_ad_administrator_login" {
  description = "The Azure AD administrator login name for the PostgreSQL server"
  type        = string
  default     = null
}

variable "azure_ad_administrator_object_id" {
  description = "The Azure AD administrator object ID for the PostgreSQL server"
  type        = string
  default     = null
}

variable "azure_ad_tenant_id" {
  description = "The Azure AD tenant ID"
  type        = string
  default     = null
}

variable "additional_azure_ad_admins" {
  description = "Additional Azure AD administrators for the PostgreSQL server"
  type = map(object({
    login     = string
    object_id = string
    tenant_id = string
  }))
  default = {}
}

variable "user_assigned_identity_id" {
  description = "The ID of the User Assigned Managed Identity for Azure AD authentication"
  type        = string
  default     = null
}

variable "tags" {
  description = "A mapping of tags to assign to the server"
  type        = map(string)
  default     = {}
}

# Alert Configuration
variable "enable_alerts" {
  description = "Enable monitoring alerts for PostgreSQL"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for PostgreSQL alerts"
  type = object({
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
    server_down = optional(object({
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
    failed_connections = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    long_running_queries = optional(object({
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