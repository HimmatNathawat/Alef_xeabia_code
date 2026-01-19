variable "name" {
  description = "The name of the virtual network"
  type        = string
}

variable "address_space" {
  description = "The address space for the virtual network"
  type        = list(string)
}

variable "location" {
  description = "The Azure region where the virtual network will be created"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group where the virtual network will be created"
  type        = string
}

variable "tags" {
  description = "Tags to apply to the virtual network"
  type        = map(string)
  default     = {}
}

variable "enable_ddos_protection" {
  description = "Enable DDoS protection on the virtual network. If true and ddos_protection_plan_id is not provided, a new plan will be created."
  type        = bool
  default     = false
}

variable "ddos_protection_plan_id" {
  description = "The ID of an existing DDoS protection plan to associate with the virtual network. If not provided and enable_ddos_protection is true, a new plan will be created."
  type        = string
  default     = null
}

variable "ddos_protection_plan_name" {
  description = "The name for the DDoS protection plan when creating a new one. If not provided, will use '{vnet_name}-ddos-plan'"
  type        = string
  default     = null
}

variable "ddos_protection_plan_location" {
  description = "The location for the DDoS protection plan when creating a new one. If not provided, will use var.location"
  type        = string
  default     = null
}

variable "use_global_ddos_plan" {
  description = "Whether to use the global shared DDoS protection plan instead of creating a new one"
  type        = bool
  default     = false
}

variable "global_ddos_plan_id" {
  description = "The ID of the global DDoS protection plan (passed from calling configuration)"
  type        = string
  default     = null
}

# Log Analytics Workspace ID for Diagnostics
variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics Workspace for storing Logic App diagnostics"
  type        = string
}

# Alert Configuration
variable "enable_alerts" {
  description = "Enable monitoring alerts for VNet"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for VNet alerts"
  type = object({
    ddos_attack = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
  })
  default = {}
}