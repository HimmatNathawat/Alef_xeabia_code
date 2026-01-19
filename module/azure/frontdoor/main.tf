# Front Door Profile
resource "azurerm_cdn_frontdoor_profile" "main" {
  name                = var.front_door_profile_name
  resource_group_name = data.azurerm_resource_group.main.name
  sku_name            = var.front_door_sku_name

  dynamic "identity" {
    for_each = var.identity != null ? [1] : []
    content {
      type         = var.identity.type
      identity_ids = var.identity.identity_ids
    }
  }

  tags = var.tags

  lifecycle {
    prevent_destroy = false
    # Ignore log_scrubbing_rule changes since it's not supported in Terraform yet
    ignore_changes = [log_scrubbing_rule]
  }
}

# Front Door Endpoints
resource "azurerm_cdn_frontdoor_endpoint" "main" {
  for_each = var.endpoints

  name                     = each.value.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
  enabled                  = each.value.enabled

  tags = lookup(each.value, "tags", null) != null ? each.value.tags : var.tags

  lifecycle {
    prevent_destroy       = false
    create_before_destroy = true
  }
}

# Dynamic Origin Groups
resource "azurerm_cdn_frontdoor_origin_group" "main" {
  for_each = var.origin_groups

  name                     = each.value.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id

  load_balancing {
    sample_size                 = each.value.load_balancing.sample_size
    successful_samples_required = each.value.load_balancing.successful_samples_required
    # Note: additional_latency_in_milliseconds may require azurerm provider version 3.85.0 or later
    # additional_latency_in_milliseconds = lookup(each.value.load_balancing, "additional_latency_in_milliseconds", null)
  }

  dynamic "health_probe" {
    for_each = each.value.health_probe != null ? [1] : []
    content {
      path                = each.value.health_probe.path
      request_type        = each.value.health_probe.request_type
      protocol            = each.value.health_probe.protocol
      interval_in_seconds = each.value.health_probe.interval_in_seconds
    }
  }

  # Session affinity and traffic restoration settings
  session_affinity_enabled                                  = lookup(each.value, "session_affinity_state", null) == "Enabled" ? true : (lookup(each.value, "session_affinity_state", null) == "Disabled" ? false : null)
  restore_traffic_time_to_healed_or_new_endpoint_in_minutes = lookup(each.value, "traffic_restoration_time_to_healed_or_new_endpoints_in_minutes", null)

  lifecycle {
    prevent_destroy = false
    # Create before destroy to avoid breaking routes that reference this origin group
    create_before_destroy = true
  }
}

# Dynamic Origins
resource "azurerm_cdn_frontdoor_origin" "main" {
  for_each = var.origins

  name                           = each.value.name
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.main[each.value.origin_group_key].id
  host_name                      = each.value.host_name
  http_port                      = each.value.http_port != null ? each.value.http_port : 80
  https_port                     = each.value.https_port
  origin_host_header             = each.value.origin_host_header
  priority                       = each.value.priority
  weight                         = each.value.weight
  certificate_name_check_enabled = each.value.certificate_name_check_enabled
  enabled                        = each.value.enabled

  lifecycle {
    prevent_destroy       = false
    create_before_destroy = true
  }
}

# Dynamic Custom Domains
resource "azurerm_cdn_frontdoor_custom_domain" "main" {
  for_each = var.custom_domains

  name                     = each.value.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
  host_name                = each.value.host_name
  dns_zone_id              = lookup(each.value, "dns_zone_id", null)

  tls {
    certificate_type        = try(each.value.tls.certificate_type, "ManagedCertificate")
    cdn_frontdoor_secret_id = try(each.value.tls.cdn_frontdoor_secret_id, null)
  }

  lifecycle {
    prevent_destroy = false
  }
}

# Dynamic Rule Sets
resource "azurerm_cdn_frontdoor_rule_set" "main" {
  for_each = var.rule_sets

  name                     = each.value.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id
}

# Dynamic Rules within Rule Sets
resource "azurerm_cdn_frontdoor_rule" "main" {
  for_each = {
    for pair in flatten([
      for rule_set_key, rule_set in var.rule_sets : [
        for rule_key, rule in lookup(rule_set, "rules", {}) : {
          key          = "${rule_set_key}_${rule_key}"
          rule_set_key = rule_set_key
          rule_key     = rule_key
          rule         = rule
        }
      ]
    ]) : pair.key => pair
  }

  name                      = each.value.rule.name
  cdn_frontdoor_rule_set_id = azurerm_cdn_frontdoor_rule_set.main[each.value.rule_set_key].id
  order                     = each.value.rule.priority
  behavior_on_match         = each.value.rule.behavior_on_match

  # Conditions - single block with all condition types collected from the list
  dynamic "conditions" {
    for_each = each.value.rule.conditions != null && length(each.value.rule.conditions) > 0 ? [1] : []
    content {
      # URL Path Condition - collect all from the conditions list
      dynamic "url_path_condition" {
        for_each = [
          for cond in each.value.rule.conditions : cond.url_path_condition
          if cond.url_path_condition != null
        ]
        content {
          operator         = url_path_condition.value.operator
          match_values     = url_path_condition.value.match_values
          negate_condition = url_path_condition.value.negate_condition
          transforms       = url_path_condition.value.transforms
        }
      }

      # Request Header Condition - collect all from the conditions list
      dynamic "request_header_condition" {
        for_each = [
          for cond in each.value.rule.conditions : cond.request_header_condition
          if cond.request_header_condition != null
        ]
        content {
          header_name      = request_header_condition.value.header_name
          operator         = request_header_condition.value.operator
          match_values     = request_header_condition.value.match_values
          negate_condition = request_header_condition.value.negate_condition
          transforms       = request_header_condition.value.transforms
        }
      }

      # Host Name Condition - collect all from the conditions list
      dynamic "host_name_condition" {
        for_each = [
          for cond in each.value.rule.conditions : cond.host_name_condition
          if cond.host_name_condition != null
        ]
        content {
          operator         = host_name_condition.value.operator
          match_values     = host_name_condition.value.match_values
          negate_condition = host_name_condition.value.negate_condition
          transforms       = host_name_condition.value.transforms
        }
      }

      # Request Method Condition - collect all from the conditions list
      dynamic "request_method_condition" {
        for_each = [
          for cond in each.value.rule.conditions : cond.request_method_condition
          if cond.request_method_condition != null
        ]
        content {
          operator         = request_method_condition.value.operator
          match_values     = request_method_condition.value.match_values
          negate_condition = request_method_condition.value.negate_condition
        }
      }

      # Query String Condition - collect all from the conditions list
      dynamic "query_string_condition" {
        for_each = [
          for cond in each.value.rule.conditions : cond.query_string_condition
          if cond.query_string_condition != null
        ]
        content {
          operator         = query_string_condition.value.operator
          match_values     = query_string_condition.value.match_values
          negate_condition = query_string_condition.value.negate_condition
          transforms       = query_string_condition.value.transforms
        }
      }

      # Remote Address Condition - collect all from the conditions list
      dynamic "remote_address_condition" {
        for_each = [
          for cond in each.value.rule.conditions : cond.remote_address_condition
          if cond.remote_address_condition != null
        ]
        content {
          operator         = remote_address_condition.value.operator
          match_values     = remote_address_condition.value.match_values
          negate_condition = remote_address_condition.value.negate_condition
        }
      }

      # Request Body Condition - collect all from the conditions list
      dynamic "request_body_condition" {
        for_each = [
          for cond in each.value.rule.conditions : cond.request_body_condition
          if cond.request_body_condition != null
        ]
        content {
          operator         = request_body_condition.value.operator
          match_values     = request_body_condition.value.match_values
          negate_condition = request_body_condition.value.negate_condition
          transforms       = request_body_condition.value.transforms
        }
      }

      # Request URI Condition - collect all from the conditions list
      dynamic "request_uri_condition" {
        for_each = [
          for cond in each.value.rule.conditions : cond.request_uri_condition
          if cond.request_uri_condition != null
        ]
        content {
          operator         = request_uri_condition.value.operator
          match_values     = request_uri_condition.value.match_values
          negate_condition = request_uri_condition.value.negate_condition
          transforms       = request_uri_condition.value.transforms
        }
      }

      # Request Scheme Condition - collect all from the conditions list
      dynamic "request_scheme_condition" {
        for_each = [
          for cond in each.value.rule.conditions : cond.request_scheme_condition
          if cond.request_scheme_condition != null
        ]
        content {
          operator         = request_scheme_condition.value.operator
          match_values     = request_scheme_condition.value.match_values
          negate_condition = request_scheme_condition.value.negate_condition
        }
      }
    }
  }

  # Actions
  dynamic "actions" {
    for_each = [1]
    content {
      # Request Header Actions
      dynamic "request_header_action" {
        for_each = each.value.rule.actions.request_header_actions != null ? each.value.rule.actions.request_header_actions : []
        content {
          header_action = request_header_action.value.header_action
          header_name   = request_header_action.value.header_name
          value         = request_header_action.value.value
        }
      }

      # Response Header Actions
      dynamic "response_header_action" {
        for_each = each.value.rule.actions.response_header_actions != null ? each.value.rule.actions.response_header_actions : []
        content {
          header_action = response_header_action.value.header_action
          header_name   = response_header_action.value.header_name
          value         = response_header_action.value.value
        }
      }

      # Route Configuration Override
      # Note: cache_configuration is defined in variables but not yet implemented in the provider
      # Cache configuration may need to be handled at the route level instead
      dynamic "route_configuration_override_action" {
        for_each = each.value.rule.actions.route_configuration_override_action != null ? [each.value.rule.actions.route_configuration_override_action] : []
        content {
          forwarding_protocol           = route_configuration_override_action.value.forwarding_protocol
          compression_enabled           = route_configuration_override_action.value.compression_enabled
          cdn_frontdoor_origin_group_id = route_configuration_override_action.value.origin_group_key != null ? azurerm_cdn_frontdoor_origin_group.main[route_configuration_override_action.value.origin_group_key].id : null
          cache_behavior                = lookup(route_configuration_override_action.value, "cache_behavior", null)
          cache_duration                = lookup(route_configuration_override_action.value, "cache_duration", null)
          query_string_caching_behavior = lookup(route_configuration_override_action.value, "query_string_caching_behavior", null)
        }
      }

      # URL Redirect Action
      dynamic "url_redirect_action" {
        for_each = each.value.rule.actions.url_redirect_action != null ? [each.value.rule.actions.url_redirect_action] : []
        content {
          redirect_type        = url_redirect_action.value.redirect_type
          destination_hostname = url_redirect_action.value.destination_hostname
          destination_path     = url_redirect_action.value.destination_path
          query_string         = url_redirect_action.value.query_string
          destination_fragment = url_redirect_action.value.destination_fragment
        }
      }

      # URL Rewrite Action
      dynamic "url_rewrite_action" {
        for_each = each.value.rule.actions.url_rewrite_action != null ? [each.value.rule.actions.url_rewrite_action] : []
        content {
          source_pattern          = url_rewrite_action.value.source_pattern
          destination             = url_rewrite_action.value.destination
          preserve_unmatched_path = url_rewrite_action.value.preserve_unmatched_path
        }
      }
    }
  }
}

# Dynamic Routes
resource "azurerm_cdn_frontdoor_route" "main" {
  for_each = var.routes

  name                          = each.value.name
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.main[each.value.endpoint_key].id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.main[each.value.origin_group_key].id
  cdn_frontdoor_origin_ids      = [for key in each.value.origin_keys : azurerm_cdn_frontdoor_origin.main[key].id]

  supported_protocols    = each.value.supported_protocols
  patterns_to_match      = each.value.patterns_to_match
  forwarding_protocol    = each.value.forwarding_protocol
  link_to_default_domain = each.value.link_to_default_domain
  https_redirect_enabled = each.value.https_redirect_enabled
  enabled                = each.value.enabled

  # Associate with custom domains
  cdn_frontdoor_custom_domain_ids = [for key in each.value.custom_domain_keys : azurerm_cdn_frontdoor_custom_domain.main[key].id]
  # Associate with rule sets
  cdn_frontdoor_rule_set_ids = [for name in each.value.rule_set_names : azurerm_cdn_frontdoor_rule_set.main[name].id]

  # Cache configuration (optional)
  dynamic "cache" {
    for_each = each.value.cache != null ? [1] : []
    content {
      compression_enabled           = each.value.cache.compression_enabled
      content_types_to_compress     = each.value.cache.content_types_to_compress
      query_string_caching_behavior = each.value.cache.query_string_caching_behavior
      query_strings                 = each.value.cache.query_strings
    }
  }

  lifecycle {
    prevent_destroy = false
  }

}

# Dynamic Security Policies
resource "azurerm_cdn_frontdoor_security_policy" "main" {
  for_each = var.security_policies

  name                     = each.value.name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.main.id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = each.value.waf_policy_id

      association {
        domain {
          cdn_frontdoor_domain_id = azurerm_cdn_frontdoor_custom_domain.main[each.value.custom_domain_keys[0]].id
        }
        patterns_to_match = ["/*"]
      }
    }
  }

  lifecycle {
    prevent_destroy = false
  }
}

# Diagnostic Settings for Front Door Profile
resource "azurerm_monitor_diagnostic_setting" "frontdoor" {
  count = var.enable_diagnostic_settings ? 1 : 0

  name                       = "${var.front_door_profile_name}-diagnostics"
  target_resource_id         = azurerm_cdn_frontdoor_profile.main.id
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.law_global.id

  # Enable diagnostic logs
  dynamic "enabled_log" {
    for_each = var.diagnostic_log_categories
    content {
      category = enabled_log.value
    }
  }

  # Enable metrics
  enabled_metric {
    category = "AllMetrics"
  }
}
