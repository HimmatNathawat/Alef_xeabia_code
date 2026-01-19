variable "resource_group_name" {
  type    = string
  
}
 
variable "maintenance_configuration_name" {
  description = "Name for the Update Manager maintenance configuration."
  type        = string
 
}
 
variable "time_zone" {
  description = "IANA/Windows time zone name used by the schedule (e.g., India Standard Time)."
  type        = string
  default     = "India Standard Time"
}
 
variable "start_date_time" {
  description = "Start date/time for the first run (format: yyyy-MM-dd HH:mm)."
  type        = string
  default     = "2025-09-01 01:00"
}
 
variable "window_duration" {
  description = "Maintenance window length (HH:mm, e.g., 02:00)."
  type        = string
  default     = "02:00"
}
 
variable "windows_classifications" {
  description = "Windows update classifications to include."
  type        = list(string)
  default     = ["Critical", "Security"]
}
 
variable "linux_classifications" {
  description = "Linux update classifications to include."
  type        = list(string)
  default     = ["Critical", "Security"]
}
 
variable "reboot_setting" {
  description = "Reboot behavior after patches: Always, IfRequired, Never."
  type        = string
  default     = "IfRequired"
}
 
variable "scope_locations" {
  description = "Limit dynamic scope to these Azure regions. Leave empty to target all."
  type        = list(string)
  default     = []
}
 
variable "scope_resource_groups" {
  description = "Limit dynamic scope to these RGs. Leave empty to target all."
  type        = list(string)
  default     = []
}
 
variable "costcentre_tag_value" {
  description = "Value for the mandatory 'costcentre' tag enforced by policy."
  type        = string
  default     = "unset"
}

variable "required_tags" {
  description = "Required governance tags to apply on the maintenance configuration."
  type        = map(string)
  default = {
    Purpose     = "unset"
    Owner       = "unset"
    Build       = "unset"
    Environment = "unset"
    Data        = "unset"
    CrownJewel  = "unset"
    BIA         = "unset"
    Created     = "unset"
  }
}
 
variable "location" {
  description = "Azure region (e.g., centralindia)."
  type        = string
  default     = "uaenorth"
}

variable "excluded_vm_names" {
  description = "Optional list of VM names to exclude from patch settings and assignments (e.g., unsupported images)."
  type        = list(string)
  default     = []
}

variable "patch_settings_settle_seconds" {
  description = "Wait time after patch settings are applied before assigning maintenance configuration (to allow Azure to register prerequisites)."
  type        = number
  default     = 300
}

variable "in_guest_user_patch_mode" {
  description = "In-guest patching mode (User, Auto)."
  type        = string
  default     = "User"
}

variable "weekly_start_date_time" {
  description = "Start date/time for weekly schedule (yyyy-MM-dd HH:mm)"
  type        = string
}

variable "monthly_start_date_time" {
  description = "Start date/time for monthly schedule (yyyy-MM-dd HH:mm)"
  type        = string
}
