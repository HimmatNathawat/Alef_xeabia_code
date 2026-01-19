# Front Door Module Variables

# Basic Configuration
variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  default = "global-shared"
}
variable "monitoring_resource_group_name" {
  description = "Name of the monitoring resource group"
  type        = string
  default = "rg-monitoring"
}

variable "front_door_profile_name" {
  description = "Name of the Front Door profile"
  type        = string
}

variable "front_door_sku_name" {
  description = "SKU name for the Front Door profile"
  type        = string
  default     = "Premium_AzureFrontDoor"
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

# Front Door Profile Identity
variable "identity" {
  description = "Identity configuration for Front Door profile"
  type = object({
    type         = string
    identity_ids = list(string)
  })
  default = null
}

# Front Door Profile Properties
variable "origin_response_timeout_seconds" {
  description = "Origin response timeout in seconds"
  type        = number
  default     = null
}

variable "log_scrubbing" {
  description = "Log scrubbing configuration"
  type = object({
    state = string
    scrubbing_rules = list(object({
      match_variable          = string
      selector_match_operator = string
      state                   = string
    }))
  })
  default = null
}

# Origin Groups Configuration
variable "origin_groups" {
  description = "Map of origin groups to create"
  type = map(object({
    name = string
    load_balancing = object({
      sample_size                        = number
      successful_samples_required        = number
      additional_latency_in_milliseconds = optional(number)
    })
    health_probe = optional(object({
      path                = string
      request_type        = string
      protocol            = string
      interval_in_seconds = number
    }))
    session_affinity_state                                         = optional(string)
    traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = optional(number)
  }))
  default = {}
}

# Origins Configuration
variable "origins" {
  description = "Map of origins to create"
  type = map(object({
    name                           = string
    origin_group_key               = string
    host_name                      = string
    http_port                      = optional(number, null)
    https_port                     = number
    origin_host_header             = optional(string, null)
    priority                       = number
    weight                         = number
    certificate_name_check_enabled = bool
    enabled                        = bool
  }))
  default = {}
}

# Custom Domains Configuration
variable "custom_domains" {
  description = "Map of custom domains to create. Note: minimum_tls_version must be TLS12 or higher (TLS10 is deprecated and will be retired March 1, 2025)"
  type = map(object({
    name        = string
    host_name   = string
    dns_zone_id = optional(string)
    tls = optional(object({
      certificate_type        = string
      minimum_tls_version     = optional(string, "TLS12") # TLS10 is deprecated, use TLS12 or higher
      cdn_frontdoor_secret_id = optional(string)
    }), null)
  }))
  default = {}
  
  validation {
    condition = alltrue([
      for domain in var.custom_domains : 
      domain.tls == null || domain.tls.minimum_tls_version == null || domain.tls.minimum_tls_version != "TLS10"
    ])
    error_message = "TLS10 is deprecated and cannot be used. Use TLS12 or higher for minimum_tls_version."
  }
}

# Routes Configuration
variable "routes" {
  description = "Map of routes to create"
  type = map(object({
    name                   = string
    endpoint_key           = string
    origin_group_key       = string
    origin_keys            = list(string)
    custom_domain_keys     = list(string)
    supported_protocols    = list(string)
    patterns_to_match      = list(string)
    forwarding_protocol    = string
    link_to_default_domain = bool
    https_redirect_enabled = bool
    enabled                = bool
    rule_set_names         = optional(list(string), [])
    cache = optional(object({
      compression_enabled           = bool
      content_types_to_compress     = list(string)
      query_string_caching_behavior = string
      query_strings                 = optional(list(string), [])
    }))
  }))
  default = {}
}

# Rule Sets Configuration
variable "rule_sets" {
  description = "Map of rule sets to create. Rules can be added to each rule set."
  type = map(object({
    name = string
    rules = optional(map(object({
      name              = string
      priority          = number
      enabled           = optional(bool, true)
      behavior_on_match = optional(string, "Continue") # Continue or Stop
      # Conditions - at least one condition block is required
      conditions = optional(list(object({
        # URL Path Condition
        url_path_condition = optional(object({
          operator         = string # Any, Equal, Contains, BeginsWith, EndsWith, LessThan, LessThanOrEqual, GreaterThan, GreaterThanOrEqual, RegEx
          match_values     = list(string)
          negate_condition = optional(bool, false)
          transforms       = optional(list(string), []) # Lowercase, Uppercase, Trim, UrlDecode, UrlEncode, RemoveNulls
        }))
        # Request Header Condition
        request_header_condition = optional(object({
          header_name      = string
          operator         = string # Any, Equal, Contains, BeginsWith, EndsWith, LessThan, LessThanOrEqual, GreaterThan, GreaterThanOrEqual, RegEx
          match_values     = list(string)
          negate_condition = optional(bool, false)
          transforms       = optional(list(string), [])
        }))
        # Host Name Condition (uses request_header_condition with Host header)
        host_name_condition = optional(object({
          operator         = string # Equal
          match_values     = list(string)
          negate_condition = optional(bool, false)
          transforms       = optional(list(string), [])
        }))
        # Request Method Condition
        request_method_condition = optional(object({
          operator         = string       # Equal
          match_values     = list(string) # GET, POST, PUT, DELETE, HEAD, OPTIONS, TRACE
          negate_condition = optional(bool, false)
        }))
        # Query String Condition
        query_string_condition = optional(object({
          operator         = string # Any, Equal, Contains, BeginsWith, EndsWith, LessThan, LessThanOrEqual, GreaterThan, GreaterThanOrEqual, RegEx
          match_values     = list(string)
          negate_condition = optional(bool, false)
          transforms       = optional(list(string), [])
        }))
        # Remote Address Condition
        remote_address_condition = optional(object({
          operator         = string # Any, IPMatch, GeoMatch
          match_values     = list(string)
          negate_condition = optional(bool, false)
        }))
        # Request Body Condition
        request_body_condition = optional(object({
          operator         = string # Any, Equal, Contains, BeginsWith, EndsWith, LessThan, LessThanOrEqual, GreaterThan, GreaterThanOrEqual, RegEx
          match_values     = list(string)
          negate_condition = optional(bool, false)
          transforms       = optional(list(string), [])
        }))
        # Request URI Condition
        request_uri_condition = optional(object({
          operator         = string # Any, Equal, Contains, BeginsWith, EndsWith, LessThan, LessThanOrEqual, GreaterThan, GreaterThanOrEqual, RegEx
          match_values     = list(string)
          negate_condition = optional(bool, false)
          transforms       = optional(list(string), [])
        }))
        # Request Scheme Condition
        request_scheme_condition = optional(object({
          operator         = string       # Equal
          match_values     = list(string) # Http, Https
          negate_condition = optional(bool, false)
        }))
      })), [])
      # Actions - at least one action is required
      actions = object({
        # Request Header Actions
        request_header_actions = optional(list(object({
          header_action = string # Append, Overwrite, Delete
          header_name   = string
          value         = optional(string)
        })), [])
        # Response Header Actions
        response_header_actions = optional(list(object({
          header_action = string # Append, Overwrite, Delete
          header_name   = string
          value         = optional(string)
        })), [])
        # Route Configuration Override
        route_configuration_override_action = optional(object({
          cache_configuration = optional(object({
            cache_behavior                  = string # HonorOrigin, OverrideAlways, OverrideIfOriginMissing
            cache_duration                  = string # Format: d.hh:mm:ss
            is_compression_enabled          = bool
            query_parameters                = string # IncludeAll, IgnoreAll, IgnoreSpecified, IncludeSpecified
            query_parameter_strip_directive = string # StripAll, StripNone, StripOnly, StripAllExcept
            query_strings                   = list(string)
          }))
          forwarding_protocol           = string # MatchRequest, HttpOnly, HttpsOnly
          compression_enabled           = bool
          origin_group_key              = optional(string) # Key to reference origin group
          cache_behavior                = optional(string) # Disabled, HonorOrigin, OverrideAlways, OverrideIfOriginMissing
          cache_duration                = optional(string) # Format: d.hh:mm:ss
          query_string_caching_behavior = optional(string) # IgnoreQueryString, UseQueryString
        }))
        # URL Redirect Action
        url_redirect_action = optional(object({
          redirect_type        = string # Moved, Found, TemporaryRedirect, PermanentRedirect
          destination_hostname = string
          destination_path     = optional(string)
          query_string         = optional(string)
          destination_fragment = optional(string)
        }))
        # URL Rewrite Action
        url_rewrite_action = optional(object({
          source_pattern          = string
          destination             = string
          preserve_unmatched_path = optional(bool, true)
        }))
      })
    })), {})
  }))
  default = {}
}

# Security Policy Configuration
variable "security_policies" {
  description = "Map of security policies to create"
  type = map(object({
    name               = string
    waf_policy_id      = string
    custom_domain_keys = list(string)
  }))
  default = {}
}

# Endpoints Configuration
variable "endpoints" {
  description = "Map of Front Door endpoints to create"
  type = map(object({
    name    = string
    enabled = bool
    tags    = optional(map(string), null)
  }))
  default = {
    endpoint = {
      name    = "endpoint"
      enabled = true
    }
  }
}

# Diagnostic Settings Configuration
variable "enable_diagnostic_settings" {
  description = "Enable diagnostic settings for Front Door"
  type        = bool
  default     = false
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics Workspace ID for diagnostic logs"
  type        = string
  default     = ""
}

variable "diagnostic_log_categories" {
  description = "List of diagnostic log categories to enable"
  type        = list(string)
  default     = ["FrontDoorAccessLog", "FrontDoorHealthProbeLog", "FrontDoorWebApplicationFirewallLog"]
}

variable "log_analytics_workspace_name" {
  description = "Log Analytics Workspace name for diagnostic logs"
  type        = string
  default     = "law-global"
}
