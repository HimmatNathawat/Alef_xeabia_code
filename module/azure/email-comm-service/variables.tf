variable "communication_service_name" {
  description = "Name of the Azure Communication Service"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "data_location" {
  description = "Data location for Communication Service (e.g., United States, Europe)"
  type        = string
  default     = "United States"
}

variable "create_resource_group" {
  description = "Whether to create a new resource group"
  type        = bool
  default     = false
}

variable "create_email_service" {
  description = "Whether to create Email Communication Service"
  type        = bool
  default     = false
}

variable "email_service_name" {
  description = "Name of the Email Communication Service"
  type        = string
  default     = null
}

variable "email_domain_name" {
  description = "Email domain name (e.g., AzureManagedDomain or custom domain)"
  type        = string
  default     = null
}

variable "email_domain_management" {
  description = "Domain management type: AzureManaged or CustomerManaged"
  type        = string
  default     = "AzureManaged"
}

variable "user_engagement_tracking_enabled" {
  description = "Enable user engagement tracking for emails"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable "sender_usernames" {
  description = "Sender usernames with display names"
  type = map(object({
    display_name = string
  }))
}

variable "diagnostic_log_analytics_workspace_id" {
  type    = string
  default = null
}

variable "enable_diagnostics" {
  description = "Enable diagnostic settings for Communication Service"
  type        = bool
  default     = false
}

variable "diagnostic_storage_account_id" {
  description = "Storage account ID for diagnostic logs"
  type        = string
  default     = null
}
