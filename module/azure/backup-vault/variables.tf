# Azure Backup Vault Variables

variable "vault_name" {
  description = "Name of the backup vault"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for the backup vault"
  type        = string
}

variable "datastore_type" {
  description = "Type of datastore for the backup vault"
  type        = string
  default     = "VaultStore"
}

variable "redundancy" {
  description = "Backup storage redundancy"
  type        = string
  default     = "LocallyRedundant"
  validation {
    condition     = contains(["LocallyRedundant", "ZoneRedundant", "GeoRedundant"], var.redundancy)
    error_message = "Redundancy must be one of: LocallyRedundant, ZoneRedundant, GeoRedundant."
  }
}

variable "soft_delete" {
  description = "Enable soft delete for the backup vault"
  type        = string
  default     = "On"
  validation {
    condition     = contains(["On", "Off"], var.soft_delete)
    error_message = "Soft delete must be either 'On' or 'Off'."
  }
}

variable "soft_delete_retention_days" {
  description = "Number of days to retain soft deleted backups"
  type        = number
  default     = 14
  validation {
    condition     = var.soft_delete_retention_days >= 7 && var.soft_delete_retention_days <= 90
    error_message = "Soft delete retention days must be between 7 and 90."
  }
}

variable "tags" {
  description = "Tags to apply to the backup vault"
  type        = map(string)
  default     = {}
}

# VM Backup Policy Variables
variable "create_vm_backup_policy" {
  description = "Whether to create a VM backup policy"
  type        = bool
  default     = true
}

variable "vm_backup_policy_name" {
  description = "Name of the VM backup policy"
  type        = string
  default     = "vm-backup-policy"
}

variable "backup_repeating_time_intervals" {
  description = "Backup repeating time intervals"
  type        = list(string)
  default     = ["R/2023-05-23T02:30:00+00:00/PT4H"]
}

variable "time_zone" {
  description = "Time zone for backup schedules"
  type        = string
  default     = "UTC"
}

variable "default_retention_duration" {
  description = "Default retention duration for backups"
  type        = string
  default     = "P7D"
}

# Retention Rules
variable "daily_retention_days" {
  description = "Number of days to retain daily backups"
  type        = number
  default     = 7
  validation {
    condition     = var.daily_retention_days >= 0
    error_message = "Daily retention days must be non-negative."
  }
}

variable "weekly_retention_days" {
  description = "Number of days to retain weekly backups"
  type        = number
  default     = 0
  validation {
    condition     = var.weekly_retention_days >= 0
    error_message = "Weekly retention days must be non-negative."
  }
}

variable "monthly_retention_days" {
  description = "Number of days to retain monthly backups"
  type        = number
  default     = 0
  validation {
    condition     = var.monthly_retention_days >= 0
    error_message = "Monthly retention days must be non-negative."
  }
}

variable "yearly_retention_days" {
  description = "Number of days to retain yearly backups"
  type        = number
  default     = 0
  validation {
    condition     = var.yearly_retention_days >= 0
    error_message = "Yearly retention days must be non-negative."
  }
}

# VM Backup Instances
variable "vm_backup_instances" {
  description = "Map of VM backup instances to create"
  type = map(object({
    virtual_machine_id = string
    policy_id          = optional(string, null)
  }))
  default = {}
}

# Diagnostics
variable "enable_diagnostics" {
  description = "Enable diagnostic settings for the backup vault"
  type        = bool
  default     = true
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID for diagnostics"
  type        = string
  default     = null
}

