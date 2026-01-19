variable "resource_group_name" {
  type        = string
  description = "Target resource group name."
}

variable "location" {
  type        = string
  description = "Azure region (e.g., UAE North)."
}

variable "app_name" {
  type        = string
  description = "Web App name (must be globally unique)."
}

variable "service_plan_id" {
  type        = string
  description = "Resource ID of the existing App Service Plan."
}

variable "public_network_access_enabled" {
  type        = bool
  default     = true
  description = "Enable public network access on the Web App."
}

# --- Container image/registry ---
variable "docker_image_name" {
  type        = string
  description = "Image name including tag, e.g. 'repo/app:latest'. For ACR, use '<acr>.azurecr.io/repo:tag'."
}

variable "docker_registry_url" {
  type        = string
  default     = null
  description = "Container registry URL, e.g. 'https://<acr>.azurecr.io'. Null for Docker Hub."
}

variable "docker_registry_username" {
  type        = string
  default     = null
  description = "Registry username when not using Managed Identity."
  sensitive   = true
}

variable "docker_registry_password" {
  type        = string
  default     = null
  description = "Registry password when not using Managed Identity."
  sensitive   = true
}

variable "use_managed_identity_for_acr" {
  type        = bool
  default     = false
  description = "Use a managed identity to pull from ACR."
}

# --- App runtime ---
variable "container_port" {
  type        = number
  default     = 80
  description = "Container port exposed by the image (sets WEBSITES_PORT)."
}

variable "startup_command" {
  type        = string
  default     = null
  description = "Optional startup command (site_config.app_command_line)."
}

variable "app_settings" {
  type        = map(string)
  default     = {}
  description = "Additional application settings."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags to apply."
}

# --- Networking ---
variable "vnet_integration_subnet_id" {
  type        = string
  default     = null
  description = "Subnet ID for Regional VNet Integration (outbound). Null to skip."
}

# --- Diagnostics ---
variable "enable_diagnostic_settings" {
  type        = bool
  default     = false
  description = "Create diagnostic settings for the Web App."
}

variable "storage_account_id_sa" {
  type        = string
  default     = null
  description = "Target Storage Account ID for diagnostics (required when diagnostics are enabled)."
}

variable "log_analytics_workspace_id" {
  type        = string
  default     = null
  description = "Target LAW for diagnostics (required when diagnostics are enabled)."
}

variable "virtual_network_backup_restore_enabled" {
  type    = bool
  default = false
}

variable "diagnostic_log_categories" {
  type = list(string)
  default = [
    "AppServiceHTTPLogs",
    "AppServiceConsoleLogs",
    "AppServiceAppLogs",
    "AppServiceAuditLogs",
    "AppServiceIPSecAuditLogs",
    "AppServicePlatformLogs"
  ]
  description = "Log categories to enable on diagnostic settings."
}

variable "diagnostic_metric_categories" {
  type        = list(string)
  default     = ["AllMetrics"]
  description = "Metric categories to enable on diagnostic settings."
}

variable "acr_id" {
  type        = string
  description = "The ACR from which image has to be extracted"
}

variable "vnet_image_pull_enabled" {
  type        = bool
  description = "Should the traffic for the image pull be routed over virtual network enabled.value"
  default     = false
}

# --- Health Check ---
variable "health_check_path" {
  type        = string
  default     = null
  description = "The path to be checked for this health check. Required when health check is enabled."
}

variable "health_check_eviction_time_in_min" {
  type        = number
  default     = null
  description = "The amount of time in minutes that a node is unhealthy before being removed from the load balancer. Possible values are between 2 and 10. Only valid in conjunction with health_check_path."
}

variable "health_check_max_ping_failure" {
  type        = number
  default     = null
  description = "The number of failed health checks before an instance is marked unhealthy. Defaults to 3 if not specified."
}

variable "ip_restriction_default_action" {
  description = "Default action for traffic that does not match any IP restriction rule. Allowed values: Allow, Deny."
  type        = string
  default     = "Allow"
}

# --- Alerts ---
variable "enable_alerts" {
  description = "Enable monitoring alerts for Web App"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "slot_ids" {
  description = "List of slot resource IDs for slot-based alerts. If provided, alerts will target slots instead of the main app."
  type        = list(string)
  default     = null
}

variable "alerts" {
  description = "Configuration for Web App alerts"
  type = object({
    health_check_status = optional(object({
      enabled       = bool
      threshold     = number
      severity      = number
      frequency     = optional(string)
      window_size   = optional(string)
      aggregation   = optional(string)
      operator      = optional(string)
      auto_mitigate = optional(bool)
      description   = optional(string)
    }))
    cpu_time = optional(object({
      enabled       = bool
      threshold     = number
      severity      = number
      frequency     = optional(string)
      window_size   = optional(string)
      aggregation   = optional(string)
      operator      = optional(string)
      auto_mitigate = optional(bool)
      description   = optional(string)
    }))
    average_memory_working_set = optional(object({
      enabled       = bool
      threshold     = number
      severity      = number
      frequency     = optional(string)
      window_size   = optional(string)
      aggregation   = optional(string)
      operator      = optional(string)
      auto_mitigate = optional(bool)
      description   = optional(string)
    }))
  })
  default = {}
}

variable "detailed_error_messages" {
  description = "Enable or disable detailed error messages for the App Service."
  type        = bool
  default     = false
}

variable "failed_request_tracing" {
  description = "Enable or disable failed request tracing for the App Service."
  type        = bool
  default     = false
}

variable "retention_in_days" {
  description = "Number of days to retain HTTP log files."
  type        = number
  default     = 0
}

variable "retention_in_mb" {
  description = "Max size in MB for HTTP log file retention."
  type        = number
  default     = 35
}
