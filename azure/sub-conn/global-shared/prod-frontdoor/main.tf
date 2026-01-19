# Data source to reference the User Assigned Identity for Front Door
data "azurerm_user_assigned_identity" "agw_kv_cert" {
  name                = "agw-kv-cert"
  resource_group_name = "rg-nprod"
}


# Local values for tags and configuration
locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }

  domain_configs = {
     demo_prod  = { host_name = "demo.alefed.com", environment = "prod" }
  }

# # Mapping of domains to origin groups for routing
  domain_to_origin_group = {
    demo_prod     = "prod-agw"
  }

# Mapping of domains to origin keys for routing
  domain_to_origin_keys = {
    demo_prod     = ["prod_appgw"]
  }
  domain_to_ruleset = {
    demo_prod = ["gccdemo"]
  }
  domain_to_endpoint = {
     demo_prod = "fd_prod"

  }
}


# Front Door module (Dynamic Configuration)
module "frontdoor" {
  source = "../../../../module/azure/frontdoor"

  # Basic Configuration
  front_door_profile_name = "fd-prod"
  front_door_sku_name     = "Premium_AzureFrontDoor"
  tags                    = local.tags

  # Front Door Profile Properties
  # Note: Identity, origin_response_timeout_seconds, and log_scrubbing are configured
  # but may require azurerm provider version 3.85.0 or later
  # If you encounter errors, check the module/azure/frontdoor/main.tf file
  # and uncomment the corresponding lines when your provider version supports them
  identity = {
    type         = "UserAssigned"
    identity_ids = [data.azurerm_user_assigned_identity.agw_kv_cert.id]
  }

  origin_response_timeout_seconds = 120

  log_scrubbing = {
    state = "Enabled"
    scrubbing_rules = [
      {
        match_variable          = "RequestUri"
        selector_match_operator = "EqualsAny"
        state                   = "Enabled"
      },
      {
        match_variable          = "RequestIPAddress"
        selector_match_operator = "EqualsAny"
        state                   = "Enabled"
      },
      {
        match_variable          = "QueryStringArgNames"
        selector_match_operator = "EqualsAny"
        state                   = "Enabled"
      }
    ]
  }

  # Origin Groups Configuration
  origin_groups = {
    "prod-agw" = {
      name           = "prod-agw"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
      health_probe                                                   = { path = "/", request_type = "GET", protocol = "Https", interval_in_seconds = 100 }
      session_affinity_state                                         = "Disabled"
      traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = 10
    }
  }

  # Origins Configuration
  origins = {
    prod_appgw = {
      name                           = "prod-appgw-origin"
      origin_group_key               = "prod-agw"
      host_name                      = "20.174.105.203"
      https_port                     = 443
      priority                       = 1
      weight                         = 1000
      certificate_name_check_enabled = false
      enabled                        = true
    }
  }

  # Endpoints Configuration (Screenshot 1)
  endpoints = {
    fd_prod = { name = "fd-prod-endpoint", enabled = true }
  }

  # Rule Sets Configuration
  rule_sets = {

    gccdemo = {
      name = "gccdemo"
      rules = {
        gccdemo = {
          name              = "gccdemo"
          priority          = 100
          behavior_on_match = "Continue"
          conditions = [
            {
              host_name_condition = {
                operator         = "Equal"
                match_values     = ["demo.alefed.com\t*.alefed.com"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            request_header_actions = [
              {
                header_action = "Append"
                header_name   = "fdHeader"
                value         = "frontdoor"
              }
            ]
          }
        }
      }
    }
  }

  # Custom Domains Configuration
  custom_domains = {
    for domain_key, domain_config in local.domain_configs : domain_key => {
      name      = "${replace(replace(domain_key, "_", ""), "-", "")}customdomain"
      host_name = domain_config.host_name
    }
  }

  # Dynamic routes generation
  # Todo remove exception for demo during gcc cutover
  routes = {
      for domain_key, domain_config in local.domain_configs : domain_key => {
      name                   = "${replace(replace(domain_key, "_", ""), "-", "")}route"
      endpoint_key           =  lookup(local.domain_to_endpoint, domain_key, "fd_prod")
      supported_protocols = ["Http", "Https"]
      patterns_to_match = ["/*"]
      forwarding_protocol    = "MatchRequest"
      origin_group_key = lookup(local.domain_to_origin_group, domain_key, "prod-agw")
      origin_keys = lookup(local.domain_to_origin_keys, domain_key, ["prod_appgw"])
      custom_domain_keys = [domain_key]
      link_to_default_domain = false
      https_redirect_enabled = true
      enabled                = true
      rule_set_names = lookup(local.domain_to_ruleset, domain_key, [])
    }
}



  # Diagnostic Settings Configuration
  enable_diagnostic_settings = true
  diagnostic_log_categories = [
    "FrontDoorAccessLog",
    "FrontDoorHealthProbeLog",
    "FrontDoorWebApplicationFirewallLog"
  ]
}
