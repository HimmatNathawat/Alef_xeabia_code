data "azurerm_key_vault" "global" {
  name                = "kv-global-alef"
  resource_group_name = "global-shared"
}

data "azurerm_key_vault_secret" "fd_header" {
  name         = "fdHeader"
  key_vault_id = data.azurerm_key_vault.global.id
}

data "azurerm_key_vault_secret" "pusher_key" {
  name         = "pusher-webhook-key"
  key_vault_id = data.azurerm_key_vault.global.id
} 

locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }

  blocked_attacker_ips = [
    "2.50.16.177/32", "178.128.18.97/32", "46.249.32.107/32", "154.12.229.4/32",
    "5.182.210.92/32", "91.73.140.146/32", "51.158.26.219/32", "194.110.203.60/32",
    "2.50.137.38/32", "18.68.23.47/32", "46.249.33.13/32", "184.170.242.202/32",
    "80.94.92.63/32", "45.12.113.218/32", "35.159.131.77/32", "194.48.168.12/32",
    "35.158.13.128/32", "109.199.101.42/32", "98.159.36.152/32", "45.152.182.152/32",
    "178.18.241.255/32", "176.204.245.27/32", "37.60.255.49/32", "92.119.179.93/32",
    "46.249.33.41/32", "35.91.67.196/32", "209.126.3.69/32", "92.96.0.128/32",
    "46.249.32.149/32", "18.199.247.40/32", "86.97.161.164/32", "92.96.3.101/32",
    "3.77.113.202/32", "185.239.208.231/32", "217.164.97.101/32", "194.163.170.19/32",
    "109.199.101.43/32", "51.15.213.8/32", "46.246.3.236/32", "92.99.101.9/32",
    "185.202.236.159/32", "3.140.225.46/32", "5.189.157.83/32", "94.59.177.101/32",
    "75.119.135.137/32", "173.212.219.35/32", "51.15.243.253/32", "91.151.90.21/32",
    "87.200.233.57/32", "109.199.120.14/32", "18.68.23.36/32", "94.59.234.84/32",
    "194.233.69.38/32", "20.92.162.191/32", "194.163.187.240/32", "52.59.154.235/32",
    "45.151.253.210/32", "194.163.187.243/32", "50.114.128.25/32", "185.215.164.193/32",
    "117.25.38.223/32", "185.182.185.23/32", "52.224.37.188/32", "35.158.186.71/32",
    "91.151.90.22/32"
  ]

  nat_gateway_ips = [
    "192.168.13.14/32", "18.159.242.76/32", "20.46.153.234/31", "54.78.116.199/32",
    "172.33.63.77/32", "18.185.212.225/32", "172.34.67.163/32", "52.31.162.198/32",
    "172.33.79.113/32", "3.17.83.1/32", "34.247.119.190/32", "3.129.99.201/32",
    "13.213.87.227/32", "40.123.225.196/32", "172.34.62.192/32", "172.33.94.166/32",
    "40.123.224.158/32", "52.29.135.210/32", "18.216.113.95/32", "18.156.153.62/32",
    "13.213.96.69/32", "35.158.62.141/32", "18.197.219.227/32", "18.197.164.82/32",
    "18.191.1.196/32", "40.119.173.181/32", "172.34.87.93/32", "192.168.12.53/32",
    "3.127.99.151/32", "3.67.143.87/32", "172.32.50.238/32", "54.171.17.247/32",
    "3.29.78.197/32", "18.159.236.155/32", "54.255.10.91/32", "34.246.114.73/32"
  ]
}

module "waf" {
  source = "../../../../module/azure/waf-policy"

  policy_name         = "qa-ccl-agw-waf"
  resource_group_name = "rg-nprod"
  location            = "uaenorth"
  tags                = local.tags

  policy_enabled                   = true
  policy_mode                      = "Prevention"
  request_body_check               = true
  file_upload_limit_mb             = 1024
  max_request_body_size_in_kb      = 1024
  request_body_inspect_limit_in_kb = 1024

  managed_rule_set_type    = "Microsoft_DefaultRuleSet"
  managed_rule_set_version = "2.1"

  # NOTE: Microsoft_BotManagerRuleSet 1.1 dropped (Module limitation - only 1 rule set supported block structure).
  # We still cannot add a second managed_rule_set block without further complex changes to loop over list of sets.

  # Secrets and IP lists moved to top of file


  custom_rules = [
    {
      name      = "AllowAFDHeader"
      priority  = 1
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "fdHeader" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = [data.azurerm_key_vault_secret.fd_header.value]
        }
      ]
    },
    {
      name      = "BlockKnownAttackerIPs"
      priority  = 2
      rule_type = "MatchRule"
      action    = "Block"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RemoteAddr" }]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = local.blocked_attacker_ips
        }
      ]
    },
    {
      name      = "SRTSignature20221116"
      priority  = 3
      rule_type = "MatchRule"
      action    = "Block"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["//"]
        },
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "Referer" }]
          operator           = "EndsWith"
          negation_condition = false
          match_values       = ["ccl-perf.old.alefed.com", "qa.int.alefed.com", "qa-ccl.nprd.alefed.com"]
        },
        {
          match_variables    = [{ variable_name = "QueryString" }]
          operator           = "GreaterThanOrEqual"
          negation_condition = false
          match_values       = ["37"]
        },
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "x-forwarded-for" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["0"]
        },
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "cache-control" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["max-age=0"]
        }
      ]
    },
    {
      name      = "blockReferer"
      priority  = 4
      rule_type = "MatchRule"
      action    = "Block"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "referer" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["booter.pw"]
          transforms         = ["Lowercase"]
        }
      ]
    },
    {
      name      = "BlockPythonAgent"
      priority  = 5
      rule_type = "MatchRule"
      action    = "Block"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "user-agent" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["python-requests/"]
        },
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "user-agent" }]
          operator           = "Regex"
          negation_condition = false
          match_values       = ["(?i)^python-requests/2\\.32\\.\\d+$"]
        }
      ]
    },
    {
      name      = "BlockYemen"
      priority  = 6
      rule_type = "MatchRule"
      action    = "Block"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RemoteAddr" }]
          operator           = "GeoMatch"
          negation_condition = false
          match_values       = ["YE"]
        }
      ]
    },
    {
      # Implements rate limiting for OTP endpoints to prevent brute-force/credential stuffing.
      name     = "guardianblockrequestsotp"
      priority = 7

      rule_type            = "RateLimitRule"
      rate_limit_duration  = "FiveMins"
      rate_limit_threshold = 100
      action               = "Block"

      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["authenticate-passwordless"]
        }
      ]
      group_rate_limit_by = "ClientAddr"
    },
    {
      name                 = "ratelimitnatgateways"
      priority             = 8
      rule_type            = "RateLimitRule"
      rate_limit_duration  = "FiveMins"
      rate_limit_threshold = 7000
      # Log mode used initially to baseline traffic from known NAT gateways before enforcing blocks.
      action = "Log"

      match_conditions = [
        {
          match_variables    = [{ variable_name = "RemoteAddr" }]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = local.nat_gateway_ips
        }
      ]
      group_rate_limit_by = "ClientAddr"
    },
    {
      name                 = "ratelimitunknownips"
      priority             = 9
      rule_type            = "RateLimitRule"
      rate_limit_duration  = "FiveMins"
      rate_limit_threshold = 3000
      # Log mode to identify and analyze traffic from unclassified/unknown IPs.
      action = "Log"

      match_conditions = [
        {
          match_variables    = [{ variable_name = "RemoteAddr" }]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = ["0.0.0.0"]
        }
      ]
      group_rate_limit_by = "ClientAddr"
    },
    {
      name      = "sizematch"
      priority  = 12
      rule_type = "MatchRule"
      # Priority gaps (10, 11) left intentionally to allow for future global block/allow rules.
      action = "Log"

      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "GreaterThan"
          negation_condition = false
          match_values       = ["512"]
        },
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "cookie" }]
          operator           = "GreaterThan"
          negation_condition = false
          match_values       = ["4093"]
        },
        {
          match_variables    = [{ variable_name = "QueryString" }]
          operator           = "GreaterThan"
          negation_condition = false
          match_values       = ["1024"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "GreaterThan"
          negation_condition = false
          match_values       = ["8192"]
        }
      ]
    },
    {
      name      = "geomatch"
      priority  = 14
      rule_type = "MatchRule"
      # Log mode to identify and analyze traffic from specific geographic regions.
      action = "Log"

      match_conditions = [
        {
          match_variables    = [{ variable_name = "RemoteAddr" }]
          operator           = "GeoMatch"
          negation_condition = false
          match_values       = ["AE"]
        }
      ]
    },
    {
      name      = "assesmentgraphqlfloat"
      priority  = 15
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/editor", "/assessment-graphql", "/wiris-quizzes"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["float"]
        }
      ]
    },
    {
      name      = "AllowOversizedRequests"
      priority  = 16
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/wigi-events", "/api/result", "/graphql"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "GreaterThan"
          negation_condition = false
          match_values       = ["3145728"]
        },
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "host" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["pact-broker.nprd.alefed.com"]
          transforms         = ["Lowercase"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "GreaterThanOrEqual"
          negation_condition = false
          match_values       = ["2095104"]
        },
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "BeginsWith"
          negation_condition = false
          match_values       = ["/graphql"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "GreaterThanOrEqual"
          negation_condition = false
          match_values       = ["204800"]
        }
      ]
    },
    {
      name      = "AllowPusher"
      priority  = 17
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "user-agent" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["pusher-webhooks"]
        },
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "x-pusher-key" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = [data.azurerm_key_vault_secret.pusher_key.value]
        }
      ]
    },
    {
      name      = "qacclallowstring"
      priority  = 18
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/editor", "/assessment-graphql", "/wiris-quizzes"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["http://www.w3.org/1998/Math/MathML"]
          transforms         = ["UrlDecode"]
        }
      ]
    },
    {
      name      = "allowMathXml"
      priority  = 19
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["http://www.w3.org/1998/Math/MathML", "http://www.w3.org/TR/MathML", "http://www.w3.org/TR/MathML3"]
          transforms         = ["UrlDecode"]
        },
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/wiris-quizzes", "/editor", "/assessment-graphql"]
        }
      ]
    },
    {
      name      = "allownatgatewayipinheader"
      priority  = 22
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RemoteAddr" }]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = local.nat_gateway_ips
        },
        {
          match_variables    = [{ variable_name = "RequestHeaders", selector = "X-Forwarded-For" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["//"]
        }
      ]
    },
    {
      name      = "allownatgateways"
      priority  = 23
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RemoteAddr" }]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = local.nat_gateway_ips
        }
      ]
    },
    {
      name      = "MicrosoftRCEruleset1"
      priority  = 30
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/assessment-in-class-game-aggregator", "/assessment-graphql", "/assignment-aggregator", "/graphql-gateway", "/organisation-graphql", "/admin-be/api/graphql"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["query", " JsonValue:query"]
        }
      ]
    },
    {
      name      = "FileInclusionRuleMSFT"
      priority  = 32
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/graphql-gateway", "/data-connector/v2/api/xapi/statements", "/lps/api/section-progress/"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["http://alefeducation.com", "https://content.int.alefed.com", "https://content.alefed.com"]
        }
      ]
    },
    {
      name      = "AllowXSSMSFTrule"
      priority  = 33
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/ai-platform/v1/farabi/helper"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["screenshot_base64"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["data:image/webp;base64"]
        }
      ]
    },
    {
      name      = "AllowURL"
      priority  = 34
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/hand", "/wiris-quizzes", "/editor"]
        }
      ]
    },
    # Note: Rule priorities 24-29 and 31 are reserved for future application-specific overrides.
    {
      name = "MicrosoftRCEruleset2"

      priority  = 35
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables    = [{ variable_name = "RequestUri" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/lps/api/section-progress/", "/graphql-gateway"]
        },
        {
          match_variables    = [{ variable_name = "RequestBody" }]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["<em>"]
        }
      ]
    }
  ]
}
