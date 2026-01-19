# ------------------------------------------------------------
# Core Configuration
# ------------------------------------------------------------
variable "resource_group_name" {
  type = string
}

variable "location" {
  type = string
}

variable "subnet_id" {
  type = string
}

# ------------------------------------------------------------
# VM Configuration
# ------------------------------------------------------------
variable "vms" {
  description = "Map of Windows VM configurations"
  type = map(object({
    size               = string
    disk_size          = number
    os_image           = map(string)
    enable_public_ip   = bool
    enable_sentinelone = bool
    notes              = string
    os_disk_caching    = optional(string, "ReadWrite")
    os_disk_type       = optional(string, "Standard_LRS")
    tags               = map(string)
  }))
}

# ------------------------------------------------------------
# NSG Configuration
# ------------------------------------------------------------
variable "enable_nsg" {
  type = bool
}

variable "nsg_rules" {
  type = list(object({
    name                         = string
    priority                     = number
    direction                    = string
    access                       = string
    protocol                     = string
    source_port_range            = string
    destination_port_range       = string
    source_address_prefixes      = list(string)
    destination_address_prefixes = list(string)
  }))
}

# ------------------------------------------------------------
# Diagnostics & Monitoring
# ------------------------------------------------------------
variable "enable_diagnostics" {
  type = bool
}

variable "log_analytics_workspace_id" {
  type = string
}

# ------------------------------------------------------------
# Key Vault & Admin Credentials
# ------------------------------------------------------------
variable "use_key_vault_credentials" {
  type = bool
}

variable "admin_password_secret_name" {
  type = string
}

variable "admin_user" {
  type = string
}

variable "admin_pass" {
  type = string
}

# ------------------------------------------------------------
# Backup Configuration
# ------------------------------------------------------------
variable "enable_backup" {
  type = bool
}

variable "backup_vault_name" {
  type = string
}

variable "backup_policy_id" {
  type = string
}

# ------------------------------------------------------------
# Boot Diagnostics
# ------------------------------------------------------------
variable "enable_boot_diagnostics" {
  type = bool
}

variable "boot_diagnostics_storage_account" {
  type = string
}

# ------------------------------------------------------------
# SentinelOne Base Switch
# ------------------------------------------------------------
variable "enable_sentinelone" {
  type = bool
}

# ------------------------------------------------------------
# Networking Defaults
# ------------------------------------------------------------
variable "pip_allocation_method" {
  type    = string
  default = "Static"
}

variable "pip_sku" {
  type    = string
  default = "Standard"
}

variable "private_ip_address_allocation" {
  type    = string
  default = "Dynamic"
}

# ------------------------------------------------------------
# SentinelOne Extension Configuration
# ------------------------------------------------------------
variable "sentinelone_extension_name" {
  description = "Name of the SentinelOne VM Extension"
  type        = string
  default     = "WindowsExtension"
}

variable "sentinelone_publisher" {
  description = "Publisher for SentinelOne Extension"
  type        = string
  default     = "SentinelOne.WindowsExtension"
}

variable "sentinelone_type" {
  description = "Type of SentinelOne extension"
  type        = string
  default     = "WindowsExtension"
}

variable "sentinelone_type_handler_version" {
  description = "Version of SentinelOne Extension Handler"
  type        = string
  default     = "1.4"
}

variable "sentinelone_auto_upgrade_minor_version" {
  description = "Whether to auto-upgrade SentinelOne extension minor version"
  type        = bool
  default     = false
}

variable "sentinelone_timeout_create" {
  description = "Timeout for creating SentinelOne extension"
  type        = string
  default     = "60m"
}

variable "sentinelone_timeout_delete" {
  description = "Timeout for deleting SentinelOne extension"
  type        = string
  default     = "120m"
}

variable "sentinelone_provision_command" {
  description = "Local command to run after SentinelOne installation"
  type        = string
  default     = "echo 'SentinelOne Installed'"
}

variable "sentinelone_site_token" {
  description = "Site token for SentinelOne deployment"
  type        = string
  sensitive   = true
}

variable "sentinelone_console_api_token" {
  description = "Console API key for SentinelOne management"
  type        = string
  sensitive   = true
}

variable "sentinelone_agent_version" {
  description = "Windows agent version of SentinelOne to install"
  type        = string
  default     = "23.2.3.358"
}

# ------------------------------------------------------------
# Tagging
# ------------------------------------------------------------
variable "tags" {
  type = map(string)
}

variable "os_type" {
  description = "The operating system type (windows or linux)"
  type        = string
  default     = "windows"
}

variable "auto_upgrade_minor_version" {
  description = "Auto upgrade minor version for the VM extension"
  type        = bool
  default     = true
}

variable "key_vault_uri" {
  description = "The URI of the Key Vault for disk encryption"
  type        = string
}

variable "key_vault_id" {
  description = "The ID of the Key Vault for disk encryption"
  type        = string
}

variable "key_encryption_algorithm" {
  description = "The algorithm for key encryption (e.g., RSA-OAEP)"
  type        = string
  default     = "RSA-OAEP"
}

variable "volume_type" {
  description = "The volume type for encryption (e.g., All)"
  type        = string
  default     = "All"
}

# ------------------------------------------------------------
# Alert Configuration
# ------------------------------------------------------------
variable "enable_alerts" {
  description = "Enable monitoring alerts for VMs"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for VM alerts"
  type = object({
    cpu_critical = optional(object({
      enabled    = bool
      threshold  = number
      severity   = number
      frequency  = optional(string)
      window_size = optional(string)
    }))
    cpu_high = optional(object({
      enabled    = bool
      threshold  = number
      severity   = number
      frequency  = optional(string)
      window_size = optional(string)
    }))
    memory_critical = optional(object({
      enabled    = bool
      threshold  = number
      severity   = number
      frequency  = optional(string)
      window_size = optional(string)
    }))
    memory_warning = optional(object({
      enabled    = bool
      threshold  = number
      severity   = number
      frequency  = optional(string)
      window_size = optional(string)
    }))
    disk_iops_high = optional(object({
      enabled    = bool
      threshold  = number
      severity   = number
      frequency  = optional(string)
      window_size = optional(string)
    }))
    not_responding = optional(object({
      enabled    = bool
      threshold  = number
      severity   = number
      frequency  = optional(string)
      window_size = optional(string)
    }))
    application_failure = optional(object({
      enabled    = bool
      threshold  = number
      severity   = number
      frequency  = optional(string)
      window_size = optional(string)
    }))
    unexpected_shutdown = optional(object({
      enabled    = bool
      severity   = number
      frequency  = optional(string)
      window_size = optional(string)
    }))
  })
  default = {}
}