locals {
  tags = {
    Purpose     = "waf-frontdoor"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }

  nat_gateway_ips = [
    "40.123.224.158/32", "3.67.143.87/32", "3.29.78.197/32", "52.29.135.210/32",
    "18.191.1.196/32", "54.171.17.247/32", "18.216.113.95/32", "18.159.242.76/32",
    "20.46.153.234/31", "13.213.96.69/32", "18.156.153.62/32", "54.78.116.199/32",
    "18.197.219.227/32", "18.185.212.225/32", "40.119.173.181/32", "3.17.83.1/32",
    "3.127.99.151/32", "34.247.119.190/32", "52.31.162.198/32", "18.197.164.82/32",
    "35.158.62.141/32", "3.129.99.201/32", "13.213.87.227/32", "18.159.236.155/32",
    "54.255.10.91/32", "40.123.225.196/32", "34.246.114.73/32", "172.33.63.77/32",
    "172.33.94.166/32", "172.33.79.113/32", "192.168.13.14/32", "192.168.12.53/32",
    "172.32.50.238/32", "172.34.62.192/32", "172.34.67.163/32", "172.34.87.93/32"
  ]

  # Additional custom rules aligned with ARM template
  # Note: Rules are defined here to preserve exact names (case-sensitive) and priorities from Azure
  additional_custom_rules = [
    {
      name     = "Jmeterrule"
      priority = 1
      type     = "MatchRule"
      action   = "Log"
      match_conditions = [{
        match_variable     = "RemoteAddr"
        operator           = "IPMatch"
        match_values       = ["20.74.227.239", "74.243.254.153", "20.74.211.140", "20.74.220.43", "74.243.254.143", "74.243.250.138", "20.74.209.193"]
        negation_condition = false
      }]
    },
    {
      name     = "SRTsignature20221116"
      priority = 2
      type     = "MatchRule"
      action   = "Block"
      match_conditions = [
        {
          match_variable     = "RequestUri"
          operator           = "Contains"
          match_values       = ["//"]
          negation_condition = false
        },
        {
          match_variable     = "QueryString"
          operator           = "GreaterThanOrEqual"
          match_values       = ["37"]
          negation_condition = false
        },
        {
          match_variable     = "RequestHeader"
          operator           = "Contains"
          match_values       = ["0"]
          selector           = "x-forwarded-for"
          negation_condition = true
        },
        {
          match_variable     = "RequestHeader"
          operator           = "Contains"
          match_values       = ["max-age=0"]
          selector           = "cache-control"
          negation_condition = false
        },
        {
          match_variable     = "RequestHeader"
          operator           = "EndsWith"
          match_values       = ["ccl-perf.old.alefed.com"]
          selector           = "referer"
          negation_condition = false
        }
      ]
    },
    {
      name     = "blockknownattackerips"
      priority = 3
      type     = "MatchRule"
      action   = "Block"
      match_conditions = [{
        match_variable     = "RemoteAddr"
        operator           = "IPMatch"
        match_values       = ["3.77.113.202/32", "185.239.208.231/32", "46.249.32.107/32", "194.163.170.19/32", "109.199.101.43/32", "51.158.26.219/32", "46.246.3.236/32", "92.99.101.9/32", "185.202.236.159/32", "5.189.157.83/32", "46.249.33.13/32", "184.170.242.202/32", "80.94.92.63/32", "45.12.113.218/32", "75.119.135.137/32", "51.15.243.253/32", "91.151.90.21/32", "194.48.168.12/32", "194.233.69.38/32", "194.163.187.240/32", "109.199.101.42/32", "98.159.36.152/32", "45.151.253.210/32", "178.18.241.255/32", "176.204.245.27/32", "194.163.187.243/32", "50.114.128.25/32", "185.215.164.193/32", "92.119.179.93/32", "185.182.185.23/32", "46.249.33.41/32", "209.126.3.69/32", "52.224.37.188/32", "46.249.32.149/32", "91.151.90.22/32", "18.199.247.40/32"]
        negation_condition = false
      }]
    },
    {
      name     = "blockreferer"
      priority = 4
      type     = "MatchRule"
      action   = "Block"
      match_conditions = [{
        match_variable     = "RequestHeader"
        operator           = "Contains"
        match_values       = ["booter.pw"]
        selector           = "referer"
        transforms         = ["Lowercase"]
        negation_condition = false
      }]
    },
    {
      name     = "guardianblockrequestsotp"
      priority = 8
      type     = "RateLimitRule"
      action   = "Block"
      rate_limit_duration_in_minutes = 5
      rate_limit_threshold           = 100
      match_conditions = [{
        match_variable     = "RequestUri"
        operator           = "Contains"
        match_values       = ["authenticate-passwordless"]
        negation_condition = false
      }]
    },
    {
      name     = "gccalbipmatch"
      priority = 9
      type     = "MatchRule"
      action   = "Block"
      match_conditions = [{
        match_variable     = "RemoteAddr"
        operator           = "IPMatch"
        match_values       = ["91.151.90.22/32"]
        negation_condition = false
      }]
    },
    {
      name     = "sizematch"
      priority = 12
      type     = "MatchRule"
      action   = "Log"
      match_conditions = [
        {
          match_variable     = "RequestUri"
          operator           = "GreaterThan"
          match_values       = ["512"]
          negation_condition = false
        },
        {
          match_variable     = "RequestHeader"
          operator           = "GreaterThan"
          match_values       = ["4093"]
          selector           = "cookie"
          negation_condition = false
        },
        {
          match_variable     = "QueryString"
          operator           = "GreaterThan"
          match_values       = ["1024"]
          negation_condition = false
        },
        {
          match_variable     = "RequestBody"
          operator           = "GreaterThan"
          match_values       = ["8192"]
          negation_condition = false
        }
      ]
    },
    {
      name     = "allownatgatewayipinheader"
      priority = 16
      type     = "MatchRule"
      action   = "Allow"
      match_conditions = [
        {
          match_variable     = "RemoteAddr"
          operator           = "IPMatch"
          match_values       = local.nat_gateway_ips
          negation_condition = false
        },
        {
          match_variable     = "RequestHeader"
          operator           = "Contains"
          match_values       = ["//"]
          selector           = "X-Forwarded-For"
          negation_condition = false
        }
      ]
    },
    {
      name     = "assesmentgraphqlfloat"
      priority = 17
      type     = "MatchRule"
      action   = "Allow"
      match_conditions = [
        {
          match_variable     = "RequestUri"
          operator           = "Contains"
          match_values       = ["/editor", "/assessment-graphql", "/wiris-quizzes"]
          negation_condition = false
        },
        {
          match_variable     = "RequestBody"
          operator           = "Contains"
          match_values       = ["float"]
          negation_condition = false
        }
      ]
    },
    {
      name     = "gccalballowstring"
      priority = 24
      type     = "MatchRule"
      action   = "Allow"
      match_conditions = [
        {
          match_variable     = "RequestUri"
          operator           = "Contains"
          match_values       = ["/editor", "/assessment-graphql", "/wiris-quizzes"]
          negation_condition = false
        },
        {
          match_variable     = "RequestBody"
          operator           = "Contains"
          match_values       = ["http://www.w3.org/1998/Math/MathML"]
          transforms         = ["UrlDecode"]
          negation_condition = false
        }
      ]
    },
    {
      name     = "MicrosoftRCEruleset1"
      priority = 30
      type     = "MatchRule"
      action   = "Allow"
      match_conditions = [
        {
          match_variable     = "RequestUri"
          operator           = "Contains"
          match_values       = ["/assessment-in-class-game-aggregator", "/assessment-graphql", "/assignment-aggregator", "/graphql-gateway", "/organisation-graphql", "/admin-be/api/graphql"]
          negation_condition = false
        },
        {
          match_variable     = "RequestBody"
          operator           = "Contains"
          match_values       = ["query"]
          negation_condition = false
        }
      ]
    },
    {
      name     = "FileInclusionRuleMSFT"
      priority = 32
      type     = "MatchRule"
      action   = "Allow"
      match_conditions = [
        {
          match_variable     = "RequestUri"
          operator           = "Contains"
          match_values       = ["/graphql-gateway", "/data-connector/v2/api/xapi/statements", "/lps/api/section-progress/"]
          negation_condition = false
        },
        {
          match_variable     = "RequestBody"
          operator           = "Contains"
          match_values       = ["https://content.alefed.com", "http://alefeducation.com", "https://content.int.alefed.com"]
          negation_condition = false
        }
      ]
    },
    {
      name     = "AllowXSSMSFTrule"
      priority = 33
      type     = "MatchRule"
      action   = "Allow"
      match_conditions = [
        {
          match_variable     = "RequestUri"
          operator           = "Contains"
          match_values       = ["/ai-platform/v1/farabi/helper"]
          negation_condition = false
        },
        {
          match_variable     = "RequestBody"
          operator           = "Contains"
          match_values       = ["screenshot_base64"]
          negation_condition = false
        },
        {
          match_variable     = "RequestBody"
          operator           = "Contains"
          match_values       = ["data:image/webp;base64"]
          negation_condition = false
        }
      ]
    },
    {
      name     = "MicrosoftRCEruleset2"
      priority = 34
      type     = "MatchRule"
      action   = "Allow"
      match_conditions = [
        {
          match_variable     = "RequestUri"
          operator           = "Contains"
          match_values       = ["/lps/api/section-progress/", "/graphql-gateway"]
          negation_condition = false
        },
        {
          match_variable     = "RequestBody"
          operator           = "Contains"
          match_values       = ["<em>"]
          negation_condition = false
        }
      ]
    },
    {
      name     = "AllowURL"
      priority = 35
      type     = "MatchRule"
      action   = "Allow"
      match_conditions = [{
        match_variable     = "RequestUri"
        operator           = "Contains"
        match_values       = ["/editor", "/wiris-quizzes", "/hand"]
        negation_condition = false
      }]
    }
  ]
}


############################################
# DATA
############################################
data "azurerm_resource_group" "rg_global_shared" {
  name = "global-shared"
}

############################################
# WAF POLICY — MAIN
############################################
module "waf_policy" {
  source              = "../../../../module/azure/waf/afd"
  waf_policy_name     = "gcc-fd-waf-policy"
  resource_group_name = data.azurerm_resource_group.rg_global_shared.name
  mode                = "Prevention"

  # Enable built-in module rules that match our requirements
  # Only enabling rules that match exact names from ARM template
  enable_block_yemen             = true # Using blockyemen in additional_custom_rules (priority 5, lowercase)
  enable_block_axios             = false # Not in ARM template
  enable_block_python_agent      = true  # BlockPythonAgent (priority 6) - exact name match

  # Disabled rules - keeping old rules in additional_custom_rules to preserve exact names (case-sensitive)
  enable_block_known_malicious_ips = false
  enable_allow_oversized_requests  = true  # Using module rule AllowOversizedRequests (priority 19)
  enable_allow_math_xml            = true  # Using module rule AllowMathXML (priority 25)
  enable_allow_pusher              = true  # Using module rule AllowPusher (priority 23)
  enable_rate_limit_nat_gateways   = true  # Using module rule RateLimitNATGateways (priority 10)
  enable_allow_nat_gateways        = true  # Using module rule AllowNATGateways (priority 15)
  enable_rate_limit_unknown_ips    = true  # Using module rule RateLimitUnknownIPs (priority 11)
  enable_geo_match_uae             = true  # Using module rule GeoMatchUAE (priority 13)

  # Configure NAT gateway IPs
  nat_gateway_ips        = local.nat_gateway_ips
  unknown_ips_rate_limit = 3000

  # Adjust priorities to match ARM template
  # BlockYemen
  priority_block_yemen = 5

  # BlockPythonAgent - ARM template has priority 6
  priority_block_python_agent = 6
  python_agent_operator       = "Regex"
  python_agent_match_values   = ["(?i)^python-requests/2\\.32\\.\\d+$"]

  # RateLimitNATGateways
  priority_rate_limit_nat_gateways = 10
  rate_limit_nat_gateways_action   = "Log"

  # AllowNATGateways
  priority_allow_nat_gateways = 15

  # RateLimitUnknownIPs
  priority_rate_limit_unknown_ips           = 11
  rate_limit_unknown_ips_action             = "Log"
  rate_limit_unknown_ips_match_values       = ["0.0.0.0/0"]
  rate_limit_unknown_ips_negation_condition = false

  # GeoMatchUAE
  priority_geo_match_uae = 13
  geo_match_uae_action   = "Log"

  # AllowOversizedRequests
  priority_allow_oversized_requests = 19
  allow_oversized_requests_match_conditions = [
    {
      match_variable     = "RequestUri"
      operator           = "Contains"
      match_values       = ["/api/result"]
      negation_condition = false
    },
    {
      match_variable     = "RequestBody"
      operator           = "GreaterThanOrEqual"
      match_values       = ["3145728"]
      negation_condition = false
    },
    {
      match_variable     = "RequestHeader"
      operator           = "Contains"
      match_values       = ["pact-broker.nprd.alefed.com"]
      selector           = "host"
      transforms         = ["Lowercase"]
      negation_condition = false
    },
    {
      match_variable     = "RequestBody"
      operator           = "GreaterThanOrEqual"
      match_values       = ["2095104"]
      negation_condition = false
    },
    {
      match_variable     = "RequestUri"
      operator           = "BeginsWith"
      match_values       = ["/graphql"]
      negation_condition = false
    },
    {
      match_variable     = "RequestBody"
      operator           = "GreaterThanOrEqual"
      match_values       = ["204800"]
      negation_condition = false
    }
  ]

  # AllowPusher
  priority_allow_pusher = 23
  allow_pusher_match_conditions = [
    {
      match_variable     = "RequestHeader"
      operator           = "Contains"
      match_values       = ["pusher-webhooks"]
      selector           = "user-agent"
      negation_condition = false
    },
    {
      match_variable     = "RequestHeader"
      operator           = "Contains"
      match_values       = ["9eaafff1d2b751dbd7cf"]
      selector           = "x-pusher-key"
      negation_condition = false
    }
  ]

  # AllowMathXML
  priority_allow_math_xml = 25
  allow_math_xml_match_conditions = [
    {
      match_variable     = "RequestBody"
      operator           = "Contains"
      match_values       = [
        "http://www.w3.org/1998/Math/MathML",
        "http://www.w3.org/TR/MathML",
        "http://www.w3.org/TR/MathML3"
      ]
      transforms         = ["UrlDecode"]
      negation_condition = false
    },
    {
      match_variable     = "RequestUri"
      operator           = "Contains"
      match_values       = [
        "/wiris-quizzes",
        "/editor",
        "/assessment-graphql"
      ]
      negation_condition = false
    }
  ]

  # Additional custom rules for unique configurations
  additional_custom_rules = local.additional_custom_rules
  tags                    = local.tags
}

############################################
# WAF POLICY — SCHOOLS
############################################
module "waf_policy_for_schools" {
  source              = "../../../../module/azure/waf/afd"
  waf_policy_name     = "schools-fd-waf-policy"
  resource_group_name = data.azurerm_resource_group.rg_global_shared.name
  mode                = "Detection"

  # Enable built-in module rules that match our requirements
  # Only enabling rules that match exact names from ARM template
  enable_block_yemen             = true # Using blockyemen in additional_custom_rules (priority 5, lowercase)
  enable_block_axios             = false # Not in ARM template
  enable_block_python_agent      = true  # BlockPythonAgent (priority 6) - exact name match

  # Disabled rules - keeping old rules in additional_custom_rules to preserve exact names (case-sensitive)
  enable_block_known_malicious_ips = false
  enable_allow_oversized_requests  = true  # Using module rule AllowOversizedRequests (priority 19)
  enable_allow_math_xml            = true  # Using module rule AllowMathXML (priority 25)
  enable_allow_pusher              = true  # Using module rule AllowPusher (priority 23)
  enable_rate_limit_nat_gateways   = true  # Using module rule RateLimitNATGateways (priority 10)
  enable_allow_nat_gateways        = true  # Using module rule AllowNATGateways (priority 15)
  enable_rate_limit_unknown_ips    = true  # Using module rule RateLimitUnknownIPs (priority 11)
  enable_geo_match_uae             = true  # Using module rule GeoMatchUAE (priority 13)

  # Configure NAT gateway IPs
  nat_gateway_ips        = local.nat_gateway_ips
  unknown_ips_rate_limit = 3000

  # Adjust priorities to match ARM template
  # BlockYemen
  priority_block_yemen = 5

  # BlockPythonAgent - ARM template has priority 6
  priority_block_python_agent = 6
  python_agent_operator       = "Regex"
  python_agent_match_values   = ["(?i)^python-requests/2\\.32\\.\\d+$"]

  # RateLimitNATGateways
  priority_rate_limit_nat_gateways = 10
  rate_limit_nat_gateways_action   = "Log"

  # AllowNATGateways
  priority_allow_nat_gateways = 15

  # RateLimitUnknownIPs
  priority_rate_limit_unknown_ips           = 11
  rate_limit_unknown_ips_action             = "Log"
  rate_limit_unknown_ips_match_values       = ["0.0.0.0/0"]
  rate_limit_unknown_ips_negation_condition = false

  # GeoMatchUAE
  priority_geo_match_uae = 13
  geo_match_uae_action   = "Log"

  # AllowOversizedRequests
  priority_allow_oversized_requests = 19
  allow_oversized_requests_match_conditions = [
    {
      match_variable     = "RequestUri"
      operator           = "Contains"
      match_values       = ["/api/result"]
      negation_condition = false
    },
    {
      match_variable     = "RequestBody"
      operator           = "GreaterThanOrEqual"
      match_values       = ["3145728"]
      negation_condition = false
    },
    {
      match_variable     = "RequestHeader"
      operator           = "Contains"
      match_values       = ["pact-broker.nprd.alefed.com"]
      selector           = "host"
      transforms         = ["Lowercase"]
      negation_condition = false
    },
    {
      match_variable     = "RequestBody"
      operator           = "GreaterThanOrEqual"
      match_values       = ["2095104"]
      negation_condition = false
    },
    {
      match_variable     = "RequestUri"
      operator           = "BeginsWith"
      match_values       = ["/graphql"]
      negation_condition = false
    },
    {
      match_variable     = "RequestBody"
      operator           = "GreaterThanOrEqual"
      match_values       = ["204800"]
      negation_condition = false
    }
  ]

  # AllowPusher
  priority_allow_pusher = 23
  allow_pusher_match_conditions = [
    {
      match_variable     = "RequestHeader"
      operator           = "Contains"
      match_values       = ["pusher-webhooks"]
      selector           = "user-agent"
      negation_condition = false
    },
    {
      match_variable     = "RequestHeader"
      operator           = "Contains"
      match_values       = ["9eaafff1d2b751dbd7cf"]
      selector           = "x-pusher-key"
      negation_condition = false
    }
  ]

  # AllowMathXML
  priority_allow_math_xml = 25
  allow_math_xml_match_conditions = [
    {
      match_variable     = "RequestBody"
      operator           = "Contains"
      match_values       = [
        "http://www.w3.org/1998/Math/MathML",
        "http://www.w3.org/TR/MathML",
        "http://www.w3.org/TR/MathML3"
      ]
      transforms         = ["UrlDecode"]
      negation_condition = false
    },
    {
      match_variable     = "RequestUri"
      operator           = "Contains"
      match_values       = [
        "/wiris-quizzes",
        "/editor",
        "/assessment-graphql"
      ]
      negation_condition = false
    }
  ]

  # Additional custom rules for unique configurations
  additional_custom_rules = local.additional_custom_rules
  tags                    = local.tags
}

############################################
# DATA SOURCES FOR FRONT DOOR
############################################
# Data source to get the Front Door profile
data "azurerm_cdn_frontdoor_profile" "fd_global" {
  name                = "fd-global"
  resource_group_name = data.azurerm_resource_group.rg_global_shared.name
}

# Local variables for custom domain names to associate with WAF policies
locals {
  # GCC WAF Policy domains
  # Note: "demo-alefed-com-a68a" domain does not exist in Azure - removed to prevent data source errors
  # If this domain needs to be associated, it must be created first in the Front Door configuration
  gcc_waf_domain_names = [
    # "demo-alefed-com-a68a"  # Domain for GCC WAF policy - commented out as it doesn't exist
  ]

  # Schools WAF Policy domains
  schools_waf_domain_names = [
    "schools-alefed-com-4b84"  # Domain for Schools WAF policy
  ]
}

# Data source to get custom domains for GCC WAF Policy
data "azurerm_cdn_frontdoor_custom_domain" "gcc_domains" {
  for_each = toset(local.gcc_waf_domain_names)

  name                = each.value
  profile_name        = data.azurerm_cdn_frontdoor_profile.fd_global.name
  resource_group_name = data.azurerm_resource_group.rg_global_shared.name
}

# Data source to get custom domains for Schools WAF Policy
data "azurerm_cdn_frontdoor_custom_domain" "schools_domains" {
  for_each = toset(local.schools_waf_domain_names)

  name                = each.value
  profile_name        = data.azurerm_cdn_frontdoor_profile.fd_global.name
  resource_group_name = data.azurerm_resource_group.rg_global_shared.name
}

############################################
# WAF POLICY ASSOCIATIONS
############################################
# Associate GCC WAF Policy with Front Door
# Only create if there are domains to associate
module "waf_association_gcc" {
  count = length(local.gcc_waf_domain_names) > 0 ? 1 : 0

  source = "../../../../module/azure/waf/frontdoor-waf-association"

  security_policy_name      = "gcc-waf-policy"
  cdn_frontdoor_profile_id  = data.azurerm_cdn_frontdoor_profile.fd_global.id
  waf_policy_id             = module.waf_policy.waf_policy_id

  associations = [
    {
      custom_domain_ids = [for domain in data.azurerm_cdn_frontdoor_custom_domain.gcc_domains : domain.id]
      patterns_to_match = ["/*"]
    }
  ]

  depends_on = [
    module.waf_policy,
    data.azurerm_cdn_frontdoor_profile.fd_global
  ]
}

# Associate Schools WAF Policy with Front Door
module "waf_association_schools" {
  source = "../../../../module/azure/waf/frontdoor-waf-association"

  security_policy_name      = "gcc-schools-waf-policy"
  cdn_frontdoor_profile_id  = data.azurerm_cdn_frontdoor_profile.fd_global.id
  waf_policy_id             = module.waf_policy_for_schools.waf_policy_id

  associations = [
    {
      custom_domain_ids = [for domain in data.azurerm_cdn_frontdoor_custom_domain.schools_domains : domain.id]
      patterns_to_match = ["/*"]
    }
  ]

  depends_on = [
    module.waf_policy_for_schools,
    data.azurerm_cdn_frontdoor_profile.fd_global
  ]
}