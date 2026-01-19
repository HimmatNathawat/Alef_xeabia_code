variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "subnet_id" {
  description = "Subnet ID for Application Gateway"
  type        = string
}

variable "private_ip_address" {
  description = "Private IP address for Application Gateway (optional)"
  type        = string
  default     = null
}

# SKU Configuration
variable "sku_name" {
  description = "SKU name for Application Gateway"
  type        = string
  default     = "Standard_v2"
}

variable "sku_tier" {
  description = "SKU tier for Application Gateway"
  type        = string
  default     = "Standard_v2"
}

variable "capacity" {
  description = "Number of instances for Application Gateway (only used when autoscale is not configured)"
  type        = number
  default     = null
}

# Auto-scaling Configuration
variable "autoscale_configuration" {
  description = "Auto-scaling configuration for Application Gateway"
  type = object({
    min_capacity = number
    max_capacity = number
  })
  default = null
}

# Backend Configuration
variable "backend_fqdns" {
  description = "List of backend FQDNs"
  type        = list(string)
  default     = []
}

variable "backend_ip_addresses" {
  description = "List of backend IP addresses"
  type        = list(string)
  default     = []
}

variable "backend_port" {
  description = "Backend port"
  type        = number
  default     = 80
}

variable "backend_protocol" {
  description = "Backend protocol"
  type        = string
  default     = "Http"
}

variable "cookie_based_affinity" {
  description = "Cookie based affinity"
  type        = string
  default     = "Disabled"
}

variable "request_timeout" {
  description = "Request timeout in seconds"
  type        = number
  default     = 20
}

# SSL Configuration - Key Vault Only
variable "ssl_certificate_name" {
  description = "Name of SSL certificate (must be stored in Key Vault)"
  type        = string
  default     = null
}

variable "key_vault_secret_id" {
  description = "Key Vault secret ID for SSL certificate (required for HTTPS)"
  type        = string
  default     = null
}

# Redirection Configuration - HTTP to HTTPS only
variable "enable_http_to_https_redirect" {
  description = "Enable HTTP to HTTPS redirection (permanent redirect)"
  type        = bool
  default     = true
}

variable "redirect_type_http_to_https" {
  description = "Redirect type for HTTP to HTTPS (Permanent or Temporary)"
  type        = string
  default     = "Permanent"
  validation {
    condition     = contains(["Permanent", "Temporary"], var.redirect_type_http_to_https)
    error_message = "Redirect type must be either 'Permanent' or 'Temporary'."
  }
}

variable "redirect_configuration_name" {
  description = "Name for redirect configuration (defaults to 'http-to-https-redirect')"
  type        = string
  default     = null
}

variable "redirect_target_listener_name" {
  description = "Target listener name for redirect (defaults to 'https-listener')"
  type        = string
  default     = null
}

variable "global_request_buffering_enabled" {
  description = "Enable request buffering in global settings"
  type        = bool
  default     = null
}

variable "global_response_buffering_enabled" {
  description = "Enable response buffering in global settings"
  type        = bool
  default     = null
}

# Health Probe Configuration
variable "health_probe_enabled" {
  description = "Enable health probe"
  type        = bool
  default     = true
}

variable "health_probe_protocol" {
  description = "Health probe protocol"
  type        = string
  default     = "Http"
}

variable "health_probe_host" {
  description = "Health probe host"
  type        = string
  default     = "127.0.0.1"
}

variable "health_probe_path" {
  description = "Health probe path"
  type        = string
  default     = "/"
}

variable "health_probe_interval" {
  description = "Health probe interval in seconds"
  type        = number
  default     = 30
}

variable "health_probe_timeout" {
  description = "Health probe timeout in seconds"
  type        = number
  default     = 30
}

variable "health_probe_unhealthy_threshold" {
  description = "Health probe unhealthy threshold"
  type        = number
  default     = 3
}

variable "default_http_settings_probe_name" {
  description = "Probe name to use for default http-settings (overrides health-probe)"
  type        = string
  default     = null
}

# WAF Configuration - Inline WAF (disabled by default, prefer external policy)
variable "waf_enabled" {
  description = "Enable WAF (inline WAF disabled by default, prefer external policy)"
  type        = bool
  default     = false
}

variable "waf_firewall_mode" {
  description = "WAF firewall mode (Detection/Prevention) - only used for inline WAF"
  type        = string
  default     = "Prevention"
}

variable "waf_rule_set_version" {
  description = "WAF rule set version (only used for inline WAF)"
  type        = string
  default     = "3.2"
}

variable "waf_managed_rules_enabled" {
  description = "Enable managed WAF rules for inline WAF (disabled by default)"
  type        = bool
  default     = false
}

variable "waf_file_upload_limit_mb" {
  description = "WAF file upload limit in MB (only used for inline WAF)"
  type        = number
  default     = 100
}

variable "waf_max_request_body_size_kb" {
  description = "WAF max request body size in KB (only used for inline WAF)"
  type        = number
  default     = 128
}

variable "waf_disabled_rule_groups" {
  description = "List of WAF rule groups to disable (only used for inline WAF)"
  type = list(object({
    rule_group_name = string
    rules           = list(string)
  }))
  default = []
}

variable "waf_exclusions" {
  description = "List of WAF exclusions (only used for inline WAF)"
  type = list(object({
    match_variable          = string
    selector                = string
    selector_match_operator = string
  }))
  default = []
}

variable "waf_custom_rules" {
  description = "List of custom WAF rules (only used for inline WAF)"
  type = list(object({
    name      = string
    priority  = number
    rule_type = string
    action    = string
    match_conditions = list(object({
      match_variables = list(object({
        variable_name = string
        selector      = string
      }))
      operator           = string
      negation_condition = bool
      match_values       = list(string)
    }))
  }))
  default = []
}

# WAF Policy Configuration - External Policy (preferred)
variable "waf_policy_id" {
  description = "ID of external WAF policy to use (preferred over inline WAF)"
  type        = string
  default     = null
}

variable "waf_policy_enabled" {
  description = "Enable WAF policy instead of inline WAF configuration (recommended)"
  type        = bool
  default     = true
}
variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}

variable "ignore_changes_enabled" {
  description = "Enable ignore_changes for additional attributes beyond tags"
  type        = bool
  default     = false
}

variable "disable_default_listeners" {
  description = "Disable creation of default http-listener and https-listener (use when providing custom listeners via extra_http_listeners)"
  type        = bool
  default     = false
}

variable "disable_default_routing_rules" {
  description = "Disable creation of default routing rules (use when providing custom rules via extra_request_routing_rules)"
  type        = bool
  default     = false
}

variable "disable_default_http_settings" {
  description = "Disable creation of default http-settings"
  type        = bool
  default     = false
}
# Managed Identity
variable "managed_identity_enabled" {
  description = "Enable managed identity"
  type        = bool
  default     = false
}

variable "user_assigned_identity_ids" {
  description = "List of User Assigned Identity IDs to assign to the Application Gateway"
  type        = list(string)
  default     = null
}

# Availability Zones
variable "availability_zones_enabled" {
  description = "Enable availability zones"
  type        = bool
  default     = true
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
  default     = ["1", "2"]
}

variable "public_ip_allocation_method" {
  description = "Allocation method for Public IP (Static or Dynamic)"
  type        = string
  default     = "Static"
  validation {
    condition     = contains(["Static", "Dynamic"], var.public_ip_allocation_method)
    error_message = "Allocation method must be either 'Static' or 'Dynamic'."
  }
}

variable "public_ip_sku" {
  description = "SKU for Public IP (Basic or Standard)"
  type        = string
  default     = "Standard"
  validation {
    condition     = contains(["Basic", "Standard"], var.public_ip_sku)
    error_message = "Public IP SKU must be either 'Basic' or 'Standard'."
  }
}

# Diagnostic Settings
variable "enable_diagnostic_settings" {
  description = "Enable diagnostic settings for the Application Gateway"
  type        = bool
  default     = true
}

variable "log_analytics_workspace_id" {
  description = "ID of the Log Analytics workspace for diagnostics"
  type        = string
  default     = null
}

variable "diagnostic_log_categories" {
  description = "List of log categories to enable for Application Gateway diagnostics"
  type        = list(string)
  default     = ["allLogs"]
}

variable "diagnostic_metric_categories" {
  description = "List of metric categories to enable for Application Gateway diagnostics"
  type        = list(string)
  default     = ["AllMetrics"]
}

# Application Insights
variable "enable_application_insights" {
  description = "Enable Application Insights for the Application Gateway"
  type        = bool
  default     = true
}

variable "app_insights_retention_days" {
  description = "Retention period for Application Insights data in days"
  type        = number
  default     = 90
}
variable "availability_zones_pip" {
  description = "List of availability zones for Public IP"
  type        = list(string)
  default     = ["1", "2", "3"]
}
# Advanced/extra configuration to mirror deployed AGW shapes
variable "extra_backend_pools" {
  description = "Additional backend pools"
  type = list(object({
    name         = string
    ip_addresses = list(string)
    fqdns        = list(string)
  }))
  default = []
}

variable "extra_http_settings" {
  description = "Additional backend HTTP settings"
  type = list(object({
    name                                 = string
    port                                 = number
    protocol                             = string
    request_timeout                      = number
    probe_name                           = optional(string)
    cookie_based_affinity                = optional(string, "Disabled")
    affinity_cookie_name                 = optional(string)
    pick_host_name_from_backend_address  = optional(bool, false)
    dedicated_backend_connection_enabled = optional(bool, false)
    trusted_root_certificate_names       = optional(list(string), [])
  }))
  default = []
}

variable "extra_http_listeners" {
  description = "Additional HTTP/HTTPS listeners"
  type = list(object({
    name                           = string
    frontend_ip_configuration_name = string
    frontend_port_name             = string
    protocol                       = string
    require_sni                    = bool
    ssl_certificate_name           = optional(string)
    host_names                     = list(string)
  }))
  default = []
}

variable "extra_probes" {
  description = "Additional health probes"
  type = list(object({
    name                = string
    protocol            = string
    host                = string
    path                = string
    interval            = number
    timeout             = number
    unhealthy_threshold = number
    status_code_ranges  = list(string)
  }))
  default = []
}

variable "extra_request_routing_rules" {
  description = "Additional request routing rules"
  type = list(object({
    name                        = string
    rule_type                   = string
    http_listener_name          = string
    backend_address_pool_name   = optional(string)
    backend_http_settings_name  = optional(string)
    priority                    = number
    redirect_configuration_name = optional(string)
  }))
  default = []
}

variable "extra_frontend_ports" {
  description = "Additional frontend ports"
  type = list(object({
    name = string
    port = number
  }))
  default = []
}

variable "extra_ssl_certificates" {
  description = "Additional SSL certificates from Key Vault"
  type = list(object({
    name                = string
    key_vault_secret_id = string
  }))
  default = []
}

variable "extra_redirect_configurations" {
  description = "Additional redirect configurations"
  type = list(object({
    name                 = string
    redirect_type        = string
    target_listener_name = string
    include_path         = bool
    include_query_string = bool
  }))
  default = []
}
