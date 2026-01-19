# Azure CDN Front Door WAF Policy
resource "azurerm_cdn_frontdoor_firewall_policy" "waf_policy" {
  name                = replace(replace(var.waf_policy_name, "-", ""), "_", "")
  resource_group_name = var.resource_group_name
  sku_name            = "Premium_AzureFrontDoor"
  enabled             = true
  mode                = var.mode

  # Managed rules - use provided managed_rules or default to standard rules
  dynamic "managed_rule" {
    for_each = length(var.managed_rules) > 0 ? var.managed_rules : [
      {
        type      = "Microsoft_DefaultRuleSet"
        version   = "2.1"
        action    = "Block"
        overrides = []
      },
      {
        type      = "Microsoft_BotManagerRuleSet"
        version   = "1.1"
        action    = "Block"
        overrides = []
      }
    ]
    content {
      type    = managed_rule.value.type
      version = managed_rule.value.version
      action  = managed_rule.value.action

      dynamic "override" {
        for_each = lookup(managed_rule.value, "overrides", [])
        content {
          rule_group_name = override.value.rule_group_name

          dynamic "rule" {
            for_each = lookup(override.value, "rules", [])
            content {
              rule_id = rule.value.rule_id
              action  = rule.value.action
              enabled = lookup(rule.value, "enabled", true)
            }
          }
        }
      }
    }
  }
  # Custom rules are driven by the `enable_*` flags and by `additional_custom_rules`.
  dynamic "custom_rule" {
    for_each = var.enable_block_known_malicious_ips ? [1] : []
    content {
      name     = "BlockKnownMaliciousIPs"
      priority = var.priority_block_known_malicious_ips
      type     = "MatchRule"
      action   = "Block"

      match_condition {
        match_variable     = "RemoteAddr"
        operator           = "IPMatch"
        match_values       = var.malicious_ips_list
        negation_condition = false
      }
    }
  }

  dynamic "custom_rule" {
    for_each = var.enable_block_yemen ? [1] : []
    content {
      name     = "BlockYemen"
      priority = var.priority_block_yemen
      type     = "MatchRule"
      action   = "Block"

      match_condition {
        match_variable     = "RemoteAddr"
        operator           = "GeoMatch"
        match_values       = ["YE"]
        negation_condition = false
      }
    }
  }

  dynamic "custom_rule" {
    for_each = var.enable_block_axios ? [1] : []
    content {
      name     = "BlockAxios"
      priority = var.priority_block_axios
      type     = "MatchRule"
      action   = "Block"

      match_condition {
        match_variable     = "RequestHeader"
        operator           = "Contains"
        match_values       = ["axios/1.5.1"]
        selector           = "user-agent"
        negation_condition = false
      }
    }
  }

  dynamic "custom_rule" {
    for_each = var.enable_block_python_agent ? [1] : []
    content {
      name     = "BlockPythonAgent"
      priority = var.priority_block_python_agent
      type     = "MatchRule"
      action   = "Block"

      match_condition {
        match_variable = "RequestHeader"
        operator = lookup({
          "Regex"      = "RegEx"
          "Equals"     = "Equal"
          "StartsWith" = "BeginsWith"
        }, var.python_agent_operator, var.python_agent_operator)
        match_values       = var.python_agent_match_values
        selector           = "user-agent"
        negation_condition = false
      }
    }
  }

  dynamic "custom_rule" {
    for_each = var.enable_allow_oversized_requests ? [1] : []
    content {
      name     = "AllowOversizedRequests"
      priority = var.priority_allow_oversized_requests
      type     = "MatchRule"
      action   = "Allow"

      dynamic "match_condition" {
        for_each = length(var.allow_oversized_requests_match_conditions) > 0 ? var.allow_oversized_requests_match_conditions : [{
          match_variable     = "RequestUri"
          operator           = "Contains"
          match_values       = ["/api/result", "/graphql"]
          selector           = null
          negation_condition = false
          transforms         = []
        }]
        content {
          match_variable = match_condition.value.match_variable
          operator = lookup({
            "Regex"      = "RegEx"
            "Equals"     = "Equal"
            "StartsWith" = "BeginsWith"
          }, match_condition.value.operator, match_condition.value.operator)
          match_values       = match_condition.value.match_values
          selector           = try(match_condition.value.selector, null)
          negation_condition = match_condition.value.negation_condition
          transforms         = try(match_condition.value.transforms, [])
        }
      }
    }
  }

  dynamic "custom_rule" {
    for_each = var.enable_allow_math_xml ? [1] : []
    content {
      name     = "AllowMathXML"
      priority = var.priority_allow_math_xml
      type     = "MatchRule"
      action   = "Allow"

      dynamic "match_condition" {
        for_each = length(var.allow_math_xml_match_conditions) > 0 ? var.allow_math_xml_match_conditions : [{
          match_variable     = "RequestUri"
          operator           = "Contains"
          match_values       = ["/wiris-quizzes", "/pluginwiris_engine", "/editor", "/assessment-graphql"]
          selector           = null
          negation_condition = false
          transforms         = []
        }]
        content {
          match_variable = match_condition.value.match_variable
          operator = lookup({
            "Regex"      = "RegEx"
            "Equals"     = "Equal"
            "StartsWith" = "BeginsWith"
          }, match_condition.value.operator, match_condition.value.operator)
          match_values       = match_condition.value.match_values
          selector           = try(match_condition.value.selector, null)
          negation_condition = match_condition.value.negation_condition
          transforms         = try(match_condition.value.transforms, [])
        }
      }
    }
  }

  dynamic "custom_rule" {
    for_each = var.enable_allow_pusher ? [1] : []
    content {
      name     = "AllowPusher"
      priority = var.priority_allow_pusher
      type     = "MatchRule"
      action   = "Allow"

      dynamic "match_condition" {
        for_each = length(var.allow_pusher_match_conditions) > 0 ? var.allow_pusher_match_conditions : [{
          match_variable     = "RequestHeader"
          operator           = "Contains"
          match_values       = ["pusher-webhooks"]
          selector           = "user-agent"
          negation_condition = false
          transforms         = []
        }]
        content {
          match_variable = match_condition.value.match_variable
          operator = lookup({
            "Regex"      = "RegEx"
            "Equals"     = "Equal"
            "StartsWith" = "BeginsWith"
          }, match_condition.value.operator, match_condition.value.operator)
          match_values       = match_condition.value.match_values
          selector           = try(match_condition.value.selector, null)
          negation_condition = match_condition.value.negation_condition
          transforms         = try(match_condition.value.transforms, [])
        }
      }
    }
  }

  dynamic "custom_rule" {
    for_each = (var.enable_rate_limit_nat_gateways && length(var.nat_gateway_ips) > 0) ? [1] : []
    content {
      name                           = "RateLimitNATGateways"
      priority                       = var.priority_rate_limit_nat_gateways
      type                           = "RateLimitRule"
      action                         = var.rate_limit_nat_gateways_action
      rate_limit_duration_in_minutes = 5
      rate_limit_threshold           = 7000

      match_condition {
        match_variable     = "RemoteAddr"
        operator           = "IPMatch"
        match_values       = var.nat_gateway_ips
        negation_condition = false
      }
    }
  }

  dynamic "custom_rule" {
    for_each = (var.enable_allow_nat_gateways && length(var.nat_gateway_ips) > 0) ? [1] : []
    content {
      name     = "AllowNATGateways"
      priority = var.priority_allow_nat_gateways
      type     = "MatchRule"
      action   = "Allow"

      match_condition {
        match_variable     = "RemoteAddr"
        operator           = "IPMatch"
        match_values       = var.nat_gateway_ips
        negation_condition = false
      }
    }
  }

  dynamic "custom_rule" {
    for_each = var.enable_rate_limit_unknown_ips ? [1] : []
    content {
      name                           = "RateLimitUnknownIPs"
      priority                       = var.priority_rate_limit_unknown_ips
      type                           = "RateLimitRule"
      action                         = var.rate_limit_unknown_ips_action
      rate_limit_duration_in_minutes = 5
      rate_limit_threshold           = var.unknown_ips_rate_limit

      match_condition {
        match_variable     = "RemoteAddr"
        operator           = "IPMatch"
        match_values       = length(var.rate_limit_unknown_ips_match_values) > 0 ? var.rate_limit_unknown_ips_match_values : var.nat_gateway_ips
        negation_condition = length(var.rate_limit_unknown_ips_match_values) > 0 ? (var.rate_limit_unknown_ips_negation_condition != null ? var.rate_limit_unknown_ips_negation_condition : false) : true
      }
    }
  }

  dynamic "custom_rule" {
    for_each = var.enable_geo_match_uae ? [1] : []
    content {
      name     = "GeoMatchUAE"
      priority = var.priority_geo_match_uae
      type     = "MatchRule"
      action   = var.geo_match_uae_action

      match_condition {
        match_variable     = "RemoteAddr"
        operator           = "GeoMatch"
        match_values       = ["AE"]
        negation_condition = false
      }
    }
  }

  # Additional custom rules provided by the caller.
  dynamic "custom_rule" {
    for_each = {
      for idx, rule in var.additional_custom_rules : tostring(idx) => {
        name                           = rule.name
        priority                       = rule.priority
        type                           = rule.type
        action                         = rule.action
        rate_limit_duration_in_minutes = rule.rate_limit_duration_in_minutes
        rate_limit_threshold           = rule.rate_limit_threshold
        match_conditions_map = {
          for mc_idx, mc in try(rule.match_conditions, []) : tostring(mc_idx) => {
            match_variable = mc.match_variable
            operator = lookup({
              "Regex"      = "RegEx"
              "Equals"     = "Equal"
              "StartsWith" = "BeginsWith"
            }, mc.operator, mc.operator)
            match_values = mc.match_values
            # Convert empty string to null - Azure provider doesn't accept empty string for selector
            selector           = try(mc.selector, null) != null && try(mc.selector, null) != "" ? mc.selector : null
            negation_condition = mc.negation_condition
            transforms         = try(mc.transforms, [])
          }
        }
      }
    }
    content {
      name     = custom_rule.value.name
      priority = custom_rule.value.priority
      type     = custom_rule.value.type
      action   = custom_rule.value.action

      rate_limit_duration_in_minutes = try(custom_rule.value.rate_limit_duration_in_minutes, null)
      rate_limit_threshold           = try(custom_rule.value.rate_limit_threshold, null)

      dynamic "match_condition" {
        for_each = custom_rule.value.match_conditions_map
        content {
          match_variable = match_condition.value.match_variable
          operator       = match_condition.value.operator
          match_values   = match_condition.value.match_values
          # Convert empty string to null - Azure provider doesn't accept empty string for selector
          selector           = try(match_condition.value.selector, null) != null && try(match_condition.value.selector, null) != "" ? match_condition.value.selector : null
          negation_condition = match_condition.value.negation_condition
          transforms         = try(match_condition.value.transforms, [])
        }
      }
    }
  }

  # Only add Created tag if tags are not empty (to match Azure state when tags are explicitly empty)
  tags = length(var.tags) > 0 ? merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  }) : var.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"], managed_rule]
  }
}
