# Azure WAF Policy Module
# This module creates a Web Application Firewall policy for Application Gateway

# WAF Policy
resource "azurerm_web_application_firewall_policy" "waf_policy" {
  name                = var.policy_name
  resource_group_name = var.resource_group_name
  location            = var.location
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  # Policy Settings
  policy_settings {
    enabled                                   = var.policy_enabled
    mode                                      = var.policy_mode
    request_body_check                        = var.request_body_check
    file_upload_enforcement                   = var.file_upload_enforcement
    file_upload_limit_in_mb                   = var.file_upload_limit_mb
    max_request_body_size_in_kb               = var.max_request_body_size_in_kb
    request_body_enforcement                  = var.request_body_enforcement
    request_body_inspect_limit_in_kb          = var.request_body_inspect_limit_in_kb
    js_challenge_cookie_expiration_in_minutes = var.js_challenge_cookie_expiration_in_minutes
  }

  # Managed Rules
  managed_rules {
    # Primary managed rule set
    managed_rule_set {
      type    = var.managed_rule_set_type
      version = var.managed_rule_set_version

      # Rule Group Overrides
      dynamic "rule_group_override" {
        for_each = var.rule_group_overrides
        content {
          rule_group_name = rule_group_override.value.rule_group_name

          dynamic "rule" {
            for_each = rule_group_override.value.rules
            content {
              id      = rule.value.id
              action  = rule.value.action
              enabled = rule.value.enabled
            }
          }
        }
      }
    }

    # Additional managed rule sets
    dynamic "managed_rule_set" {
      for_each = var.additional_managed_rule_sets
      content {
        type    = managed_rule_set.value.type
        version = managed_rule_set.value.version
      }
    }

    # Disabled Rule Groups
    dynamic "exclusion" {
      for_each = var.disabled_rule_groups
      content {
        match_variable          = "RuleGroup"
        selector                = exclusion.value.rule_group_name
        selector_match_operator = "Equals"
      }
    }

    # Managed Rule Exclusions (for specific rules based on match variables)
    dynamic "exclusion" {
      for_each = var.managed_rule_exclusions
      content {
        match_variable          = exclusion.value.match_variable
        selector                = exclusion.value.selector
        selector_match_operator = exclusion.value.selector_match_operator

        dynamic "excluded_rule_set" {
          for_each = exclusion.value.excluded_rule_set != null ? [exclusion.value.excluded_rule_set] : []
          content {
            type    = excluded_rule_set.value.type
            version = excluded_rule_set.value.version

            dynamic "rule_group" {
              for_each = excluded_rule_set.value.rule_groups != null ? excluded_rule_set.value.rule_groups : []
              content {
                rule_group_name = rule_group.value.rule_group_name
                excluded_rules  = rule_group.value.excluded_rules
              }
            }
          }
        }
      }
    }
  }

  # Custom Rules
  dynamic "custom_rules" {
    for_each = var.custom_rules
    content {
      name      = custom_rules.value.name
      priority  = custom_rules.value.priority
      rule_type = custom_rules.value.rule_type
      action    = custom_rules.value.action

      rate_limit_duration  = custom_rules.value.rate_limit_duration
      rate_limit_threshold = custom_rules.value.rate_limit_threshold
      group_rate_limit_by  = custom_rules.value.group_rate_limit_by

      dynamic "match_conditions" {
        for_each = custom_rules.value.match_conditions
        content {
          dynamic "match_variables" {
            for_each = match_conditions.value.match_variables
            content {
              variable_name = match_variables.value.variable_name
              # Only include selector if it's provided (not null)
              selector = match_variables.value.selector
            }
          }
          operator           = match_conditions.value.operator
          negation_condition = match_conditions.value.negation_condition
          match_values       = match_conditions.value.match_values
          transforms         = match_conditions.value.transforms
        }
      }
    }
  }

  lifecycle {
    create_before_destroy = true
    ignore_changes = [
      tags["Created"]
    ]
  }
}