# Core
variable "storage_account_id_sa" {
  type = string
  description = "ID of the storage account"
  default     = null
}

variable "resource_group_name" {
  type        = string
  description = "Resource group name for all resources."
}

variable "location" {
  type        = string
  description = "Azure region for all resources."
}

variable "tags" {
  type        = map(string)
  description = "Tags to apply to all resources."
  default     = {}
}

# Service Plan
variable "service_plan_id" {
  type        = string
  description = "ID of the App Service plan."
}

# Log Analytics Integration
variable "log_analytics_workspace_id" {
  type        = string
  description = "The ID of the Log Analytics workspace for Application Insights"
  default     = null
}

variable "application_insights_enabled" {
  type        = bool
  description = "Whether to enable Application Insights for the function app"
  default     = false
}

variable "application_insights_name" {
  type        = string
  description = "Name of the Application Insights instance"
  default     = null
}


# Function App
variable "function_app_name" {
  type        = string
  description = "Name of the Function App."
}

variable "https_only" {
  type        = bool
  description = "Force HTTPS only on the Function App."
}

variable "identity_type" {
  type        = string
  description = "Managed identity type for the Function App."
}

# Storage (required by Function App)
variable "storage_account_name" {
  type        = string
  description = "Name of the Storage Account used by the Function App."
}

# storage_account_key removed - using managed identity only

variable "storage_account_id" {
  type = string
}

variable "storage_account_connection_string" {
  type        = string
  description = "Connection string for the storage account (required for content storage)"
  sensitive   = true
}

variable "storage_uses_managed_identity" {
  type        = bool
  description = "When true, the Function App uses Managed Identity for storage access."
  default     = true
}

# Site config & stack
variable "vnet_route_all_enabled" {
  type        = bool
  description = "Route all outbound traffic into the VNet integration."
}

variable "python_version" {
  type        = string
  description = "Python version for the Function App runtime."
  default     = null
}

variable "node_version" {
  type        = string
  description = "Node version for the Function App runtime."
  default     = null
}

variable "dotnet_version" {
  type        = string
  description = "Dotnet version for the Function App runtime."
  default     = null
}

variable "java_version" {
  type        = string
  description = "Java version for the Function App runtime."
  default     = null
}

variable "powershell_core_version" {
  type        = string
  description = "PowerShell Core version for the Function App runtime."
  default     = null
}

# App settings
variable "functions_worker_runtime" {
  type        = string
  description = "FUNCTIONS_WORKER_RUNTIME app setting (python, node, dotnet, java, powershell)."
  
  validation {
    condition = contains(["python", "node", "dotnet", "java", "powershell"], var.functions_worker_runtime)
    error_message = "functions_worker_runtime must be one of: python, node, dotnet, java, powershell."
  }
}

variable "website_run_from_package" {
  type        = string
  description = "WEBSITE_RUN_FROM_PACKAGE app setting (use '1' to run from package)."
}

variable "azurewebjobsstorage_credential" {
  type        = string
  description = "AzureWebJobsStorage__credential app setting (e.g., 'managedidentity')."
}

variable "app_settings" {
  type        = map(string)
  description = "Additional app settings to merge over the defaults."
  default     = {}
}

# VNet Integration
variable "vnet_outbound_subnet_id" {
  type        = string
  description = "Subnet ID for Function App VNet (Swift) integration. If null, integration is skipped."
  default     = null
}

variable "create_private_endpoint" {
  type        = bool
  description = "Whether to create private endpoint for the function app."
  default     = true
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Whether public network access is enabled for the function app."
  default     = true
}

# Diagnostic Settings
variable "enable_diagnostic_settings" {
  type        = bool
  description = "Enable diagnostic settings for the function app"
  default     = true
}

variable "diagnostic_log_categories" {
  type        = list(string)
  description = "List of log categories to enable for function app diagnostics"
  default     = ["FunctionAppLogs"]
}

variable "diagnostic_metric_categories" {
  type        = list(string)
  description = "List of metric categories to enable for function app diagnostics"
  default     = ["AllMetrics"]
}

# Alert Configuration
variable "enable_alerts" {
  description = "Enable monitoring alerts for Function App"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for Function App alerts"
  type = object({
    app_down = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    memory_oom = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    timeout = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    throttling = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    response_time_high = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    queue_backlog = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    exception_rate = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    dependency_failures = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
    slow_requests = optional(object({
      enabled                 = bool
      severity                = number
      frequency               = optional(string)
      window_size             = optional(string)
      alert_sensitivity       = optional(string)
      evaluation_total_count  = optional(number)
      evaluation_failure_count = optional(number)
    }))
    low_availability = optional(object({
      enabled   = bool
      threshold = number
      severity  = number
      frequency = optional(string)
      window_size = optional(string)
    }))
  })
  default = {}
}