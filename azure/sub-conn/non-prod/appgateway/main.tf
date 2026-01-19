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
} 

# Data source to reference existing appgateway subnet
# This Application Gateway serves as backend services for Fortinet Firewall
# Traffic Flow: Internet → Fortinet Firewall → Application Gateway → Internal Subnet
data "azurerm_subnet" "appgateway_subnet" {
  name                 = "sub-app-gw"
  virtual_network_name = "vnet-nprod"  
  resource_group_name  = "rg-nprod"
}
# Data source to fetch backend IP address from AKS internal load balancer
data "azurerm_lb" "aks_internal_lb" {
  provider = azurerm.nprd
  name                = "kubernetes-internal"
  resource_group_name = "mc_rg-nprd_aks-nprd_uaenorth"
}

data "azurerm_log_analytics_workspace" "law_global" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

# Data source to reference Global Key Vault for SSL certificates
data "azurerm_key_vault" "global_keyvault" {
  name                = "kv-global-alef"
  resource_group_name = "global-shared"
}

# Existing WAF policies used by listeners (for firewall_policy_id)
data "azurerm_web_application_firewall_policy" "nprd_agw_waf" {
  name                = "nprd-agw-waf"
  resource_group_name = "rg-nprod"
}

data "azurerm_web_application_firewall_policy" "ibdaa_nprod_agw_waf" {
  name                = "ibdaa-nprod-agw-waf"
  resource_group_name = "rg-nprod"
}

data "azurerm_web_application_firewall_policy" "qa_agw_waf" {
  name                = "qa-agw-waf"
  resource_group_name = "rg-nprod"
}

data "azurerm_web_application_firewall_policy" "qa_ccl_agw_waf" {
  name                = "qa-ccl-agw-waf"
  resource_group_name = "rg-nprod"
}

# Get SSL certificate secret ID from Key Vault
data "azurerm_key_vault_certificate" "ssl_certificate" {
  name         = "star-nprd-alefed"
  key_vault_id = data.azurerm_key_vault.global_keyvault.id
}

# Extra SSL certificates used by listeners
data "azurerm_key_vault_certificate" "star_alefed_com" {
  name         = "star-alefed-com"
  key_vault_id = data.azurerm_key_vault.global_keyvault.id
}

data "azurerm_key_vault_certificate" "star_devops_alefed" {
  name         = "star-devops-alefed-com"
  key_vault_id = data.azurerm_key_vault.global_keyvault.id
}

data "azurerm_key_vault_certificate" "star_int_alefed_com_devops" {
  name         = "star-int-alefed-com-devops"
  key_vault_id = data.azurerm_key_vault.global_keyvault.id
}

data "azurerm_key_vault_certificate" "old_alefed_com" {
  name         = "old-alefed-com"
  key_vault_id = data.azurerm_key_vault.global_keyvault.id
}

# Get User Assigned Managed Identity for Key Vault access
data "azurerm_user_assigned_identity" "agw_kv_cert" {
  name                = "agw-kv-cert"
  resource_group_name = "rg-nprod"
}

# UserAssigned Managed Identity for Key Vault access using module
#module "appgw_identity" {
#  source = "../../../../module/azure/managed-identity"
  
#  identity_name       = "nprod-appgw-identity"
#  resource_group_name = "rg-nprod"
#  location            = "UAE North"
#  tags = merge(local.tags, {
#    Purpose = "appgw-identity"
#    Environment = "nprod-appgw"
#    Created = formatdate("YYYY-MM-DD", timestamp())
#  })

# }

# Key Vault Access Policy for the managed identity using module
#module "appgw_keyvault_access" {
#  source = "../../../../module/azure/keyvault-access-policy"
  
#      key_vault_id = data.azurerm_key_vault.global_keyvault.id
#   tenant_id    = data.azurerm_client_config.current.tenant_id
#  object_id    = module.appgw_identity.managed_identity_principal_id

  # Permissions for SSL certificates
#  secret_permissions = [
#    "Get",
#    "List"
#  ]

  # Permissions for certificates
#  certificate_permissions = [
#    "Get",
#    "List"
#  ]
#  tags = merge(local.tags, {
#    Purpose = "appgw-keyvault-access"
#    Environment = "nprod"
#    Created = formatdate("YYYY-MM-DD", timestamp())
 # })
# }


# Get current Azure client configuration
data "azurerm_client_config" "current" {}

    # Regional WAF Policy using dedicated module - WITH MANAGED RULES (Required by Azure)
  module "appgw_waf_policy" {
    source = "../../../../module/azure/waf-policy"
    
    policy_name         = "nprod-appgw-waf-policy"
    resource_group_name = "rg-nprod"
    location            = "UAE North"
    
    # Policy Settings
    policy_enabled        = true
  policy_mode           = "Detection"
    request_body_check    = true
    file_upload_limit_mb  = 100
    
    # MANAGED RULES - Required by Azure for WAF policies
  managed_rule_set_type    = "Microsoft_DefaultRuleSet"
  managed_rule_set_version = "2.1"
    
  # Custom WAF Rules - match current Azure state (prevents drift)
    custom_rules = [
      {
        name      = "AllowAFDHeader"
        priority  = 1
        rule_type = "MatchRule"
        action    = "Allow"
        match_conditions = [
          {
            match_variables = [
              {
                variable_name = "RequestHeaders"
              selector      = "fdHeader"
              }
            ]
            operator           = "Contains"
            negation_condition = false
          match_values       = ["c89dyunbfff9872d"]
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
          match_variables = [
            {
              variable_name = "RemoteAddr"
            }
          ]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = [
            "2.50.16.177/32",
            "178.128.18.97/32",
            "46.249.32.107/32",
            "154.12.229.4/32",
            "5.182.210.92/32",
            "91.73.140.146/32",
            "51.158.26.219/32",
            "194.110.203.60/32",
            "2.50.137.38/32",
            "18.68.23.47/32",
            "46.249.33.13/32",
            "184.170.242.202/32",
            "80.94.92.63/32",
            "45.12.113.218/32",
            "35.159.131.77/32",
            "194.48.168.12/32",
            "35.158.13.128/32",
            "109.199.101.42/32",
            "98.159.36.152/32",
            "45.152.182.152/32",
            "178.18.241.255/32",
            "176.204.245.27/32",
            "37.60.255.49/32",
            "92.119.179.93/32",
            "46.249.33.41/32",
            "35.91.67.196/32",
            "209.126.3.69/32",
            "92.96.0.128/32",
            "46.249.32.149/32",
            "18.199.247.40/32",
            "86.97.161.164/32",
            "92.96.3.101/32",
            "3.77.113.202/32",
            "185.239.208.231/32",
            "217.164.97.101/32",
            "194.163.170.19/32",
            "109.199.101.43/32",
            "51.15.213.8/32",
            "46.246.3.236/32",
            "92.99.101.9/32",
            "185.202.236.159/32",
            "3.140.225.46/32",
            "5.189.157.83/32",
            "94.59.177.101/32",
            "75.119.135.137/32",
            "173.212.219.35/32",
            "51.15.243.253/32",
            "91.151.90.21/32",
            "87.200.233.57/32",
            "109.199.120.14/32",
            "18.68.23.36/32",
            "94.59.234.84/32",
            "194.233.69.38/32",
            "20.92.162.191/32",
            "194.163.187.240/32",
            "52.59.154.235/32",
            "45.151.253.210/32",
            "194.163.187.243/32",
            "50.114.128.25/32",
            "185.215.164.193/32",
            "117.25.38.223/32",
            "185.182.185.23/32",
            "52.224.37.188/32",
            "35.158.186.71/32",
            "91.151.90.22/32"
          ]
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
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["//"]
        },
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "Referer" }
          ]
          operator           = "EndsWith"
          negation_condition = false
          match_values       = ["ccl-perf.old.alefed.com", "qa.int.alefed.com"]
        },
        {
          match_variables = [
            { variable_name = "QueryString" }
          ]
          operator           = "GreaterThanOrEqual"
          negation_condition = false
          match_values       = ["37"]
        },
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "x-forwarded-for" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["0"]
        },
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "cache-control" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["max-age=0"]
        }
      ]
    },
    {
      name      = "BlockPythonAgent"
      priority  = 4
      rule_type = "MatchRule"
      action    = "Block"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "user-agent" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["python-requests/"]
        },
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "user-agent" }
          ]
          operator           = "Regex"
          negation_condition = false
          match_values       = ["(?i)^python-requests/2\\.32\\.\\d+$"]
        }
      ]
    },
    {
      name      = "BlockAXIOSpython"
      priority  = 5
      rule_type = "MatchRule"
      action    = "Block"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "user-agent" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["axios/1.5.1", "python-requests/2.32.0"]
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
          match_variables = [
            { variable_name = "RemoteAddr" }
          ]
          operator           = "GeoMatch"
          negation_condition = false
          match_values       = ["YE"]
        }
      ]
    },
    {
      name      = "RestrictAccesstoAtlantis"
      priority  = 7
      rule_type = "MatchRule"
      action    = "Block"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "Host" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["atlantis-az.alefed.com"]
        }
      ]
    },
    {
      name      = "blockReferer"
      priority  = 8
      rule_type = "MatchRule"
      action    = "Block"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "referer" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["booter.pw"]
          transforms         = ["Lowercase"]
        }
      ]
    },
    {
      name                 = "guardianblockrequestsotp"
      priority             = 9
      rule_type            = "RateLimitRule"
      action               = "Block"
      enabled              = true
      rate_limit_threshold = 100
      rate_limit_duration  = "FiveMins"
      group_rate_limit_by  = "ClientAddr"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["authenticate-passwordless"]
        }
      ]
    },
    {
      name                 = "ratelimitnatgateways"
      priority             = 10
      rule_type            = "RateLimitRule"
      action               = "Log"
      enabled              = true
      rate_limit_threshold = 7000
      rate_limit_duration  = "FiveMins"
      group_rate_limit_by  = "ClientAddr"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RemoteAddr" }
          ]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = ["192.168.13.14/32","18.159.242.76/32","20.46.153.234/31","54.78.116.199/32","172.33.63.77/32","18.185.212.225/32","172.34.67.163/32","52.31.162.198/32","172.33.79.113/32","3.17.83.1/32","34.247.119.190/32","3.129.99.201/32","13.213.87.227/32","40.123.225.196/32","172.34.62.192/32","172.33.94.166/32","40.123.224.158/32","52.29.135.210/32","18.216.113.95/32","18.156.153.62/32","13.213.96.69/32","35.158.62.141/32","18.197.219.227/32","18.197.164.82/32","18.191.1.196/32","40.119.173.181/32","172.34.87.93/32","192.168.12.53/32","3.127.99.151/32","3.67.143.87/32","172.32.50.238/32","54.171.17.247/32","3.29.78.197/32","18.159.236.155/32","54.255.10.91/32","34.246.114.73/32"]
        }
      ]
    },
    {
      name      = "ratelimitunknownips"
      priority  = 11
      rule_type = "RateLimitRule"
      action    = "Log"
      enabled   = true
      rate_limit_threshold = 3000
      rate_limit_duration  = "FiveMins"
      group_rate_limit_by  = "ClientAddr"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RemoteAddr" }
          ]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = ["0.0.0.0"]
        }
      ]
    },
    {
      name      = "sizematch"
      priority  = 12
      rule_type = "MatchRule"
      action    = "Log"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "GreaterThan"
          negation_condition = false
          match_values       = ["512"]
        },
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "cookie" }
          ]
          operator           = "GreaterThan"
          negation_condition = false
          match_values       = ["4093"]
        },
        {
          match_variables = [
            { variable_name = "QueryString" }
          ]
          operator           = "GreaterThan"
          negation_condition = false
          match_values       = ["1024"]
        },
        {
          match_variables = [
            { variable_name = "RequestBody" }
          ]
          operator           = "GreaterThan"
          negation_condition = false
          match_values       = ["8192"]
        }
      ]
    },
    {
      name      = "geomatch"
      priority  = 13
      rule_type = "MatchRule"
      action    = "Log"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RemoteAddr" }
          ]
          operator           = "GeoMatch"
          negation_condition = false
          match_values       = ["AE"]
        }
      ]
    },
    {
      name      = "AllowSpecificIPsForAtlantis"
      priority  = 14
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RemoteAddr" }
          ]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = ["192.30.252.0/22","185.199.108.0/22","140.82.112.0/20","143.55.64.0/20"]
        },
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "Host" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["atlantis-az.alefed.com"]
        }
      ]
    },
    {
      name      = "Allowedpath"
      priority  = 15
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/graphql","/api/result","/wiris-quizzes","/pluginwiris_engine","/editor","/assessment-graphql"]
        }
      ]
    },
    {
      name      = "AllowOversizedRequests"
      priority  = 17
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/wigi-events","/api/result","/graphql"]
        },
        {
          match_variables = [
            { variable_name = "RequestBody" }
          ]
          operator           = "GreaterThan"
          negation_condition = false
          match_values       = ["3145728"]
        },
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "host" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["pact-broker.nprd.alefed.com"]
          transforms         = ["Lowercase"]
        },
        {
          match_variables = [
            { variable_name = "RequestBody" }
          ]
          operator           = "GreaterThanOrEqual"
          negation_condition = false
          match_values       = ["2095104"]
        },
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "BeginsWith"
          negation_condition = false
          match_values       = ["/graphql"]
        },
        {
          match_variables = [
            { variable_name = "RequestBody" }
          ]
          operator           = "GreaterThanOrEqual"
          negation_condition = false
          match_values       = ["204800"]
        }
      ]
    },
    {
      name      = "AllowPusher"
      priority  = 18
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "user-agent" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["pusher-webhooks"]
        },
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "x-pusher-key" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["9eaafff1d2b751dbd7cf"]
        }
      ]
    },
    {
      name      = "allowStrings"
      priority  = 19
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/wiris-quizzes","/editor","/assessment-graphql","/pluginwiris_engine"]
        },
        {
          match_variables = [
            { variable_name = "RequestBody" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["http://www.w3.org/1998/Math/MathML"]
          transforms         = ["UrlDecode"]
        }
      ]
    },
    {
      name      = "allowMathXml"
      priority  = 20
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestBody" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["http://www.w3.org/1998/Math/MathML","http://www.w3.org/TR/MathML","http://www.w3.org/TR/MathML3"]
          transforms         = ["UrlDecode"]
        },
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/wiris-quizzes","/editor","/assessment-graphql"]
        }
      ]
    },
    {
      name      = "exclide"
      priority  = 21
      rule_type = "MatchRule"
      action    = "Allow"
      # enabled   = false
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestCookies", selector = "alef-student-frontend" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["*"]
        }
        ]
    },
    {
      name      = "assesmentgraphqlfloat"
      priority  = 25
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/editor","/assessment-graphql","/wiris-quizzes"]
        },
        {
          match_variables = [
            { variable_name = "RequestBody" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["float"]
        }
      ]
    },
    {
      name      = "qaalballowstring"
      priority  = 27
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/editor","/assessment-graphql","/wiris-quizzes"]
        },
        {
          match_variables = [
            { variable_name = "RequestBody" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["http://www.w3.org/1998/Math/MathML"]
          transforms         = ["UrlDecode"]
        }
      ]
    },
    {
      name      = "allownatgatewayipinheader"
      priority  = 28
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RemoteAddr" }
          ]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = ["192.168.13.14/32","18.159.242.76/32","20.46.153.234/31","54.78.116.199/32","172.33.63.77/32","18.185.212.225/32","172.34.67.163/32","52.31.162.198/32","172.33.79.113/32","3.17.83.1/32","34.247.119.190/32","3.129.99.201/32","13.213.87.227/32","40.123.225.196/32","172.34.62.192/32","172.33.94.166/32","40.123.224.158/32","52.29.135.210/32","18.216.113.95/32","18.156.153.62/32","13.213.96.69/32","35.158.62.141/32","18.197.219.227/32","18.197.164.82/32","18.191.1.196/32","40.119.173.181/32","172.34.87.93/32","192.168.12.53/32","3.127.99.151/32","3.67.143.87/32","172.32.50.238/32","54.171.17.247/32","3.29.78.197/32","18.159.236.155/32","54.255.10.91/32","34.246.114.73/32"]
        },
        {
          match_variables = [
            { variable_name = "RequestHeaders", selector = "X-Forwarded-For" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["//"]
        }
      ]
    },
    {
      name      = "allownatgateways"
      priority  = 29
      rule_type = "MatchRule"
      action    = "Allow"
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RemoteAddr" }
          ]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = ["192.168.13.14/32","18.159.242.76/32","20.46.153.234/31","54.78.116.199/32","172.33.63.77/32","18.185.212.225/32","172.34.67.163/32","52.31.162.198/32","172.33.79.113/32","3.17.83.1/32","34.247.119.190/32","3.129.99.201/32","13.213.87.227/32","40.123.225.196/32","172.34.62.192/32","172.33.94.166/32","40.123.224.158/32","52.29.135.210/32","18.216.113.95/32","18.156.153.62/32","13.213.96.69/32","35.158.62.141/32","18.197.219.227/32","18.197.164.82/32","18.191.1.196/32","40.119.173.181/32","172.34.87.93/32","192.168.12.53/32","3.127.99.151/32","3.67.143.87/32","172.32.50.238/32","54.171.17.247/32","3.29.78.197/32","18.159.236.155/32","54.255.10.91/32","34.246.114.73/32"]
        }
      ]
    },
    {
      name      = "Internal"
      priority  = 30
      rule_type = "MatchRule"
      action    = "Allow"
      # enabled   = false
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RemoteAddr" }
          ]
          operator           = "IPMatch"
          negation_condition = false
          match_values       = ["10.200.1.4"]
        }
      ]
    },
    {
      name      = "falsepositive"
      priority  = 31
      rule_type = "MatchRule"
      action    = "Allow"
      # enabled   = false
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = [" /http-event-receiver/v1/user/heartbeat","/statements","/heartbeat",".css",".woff",".ttf","/j_spring_security_check","/logout","/content/*","/content/alef-assessment"]
        }
      ]
    },
    {
      name      = "FalsePositivePath"
      priority  = 90
      rule_type = "MatchRule"
      action    = "Allow"
      # enabled   = false
      match_conditions = [
        {
          match_variables = [
            { variable_name = "RequestUri" }
          ]
          operator           = "Contains"
          negation_condition = false
          match_values       = ["/static/*","/images/*","/fonts/*","/api/auth/*","/favicon.ico","/graphql-gateway/*","/notifications/api/v1/push-notifications/authenticate",".js",".svg",".png"]
        }
      ]
      }
    ]
    tags = local.tags
  }
  


# Application Gateway Module
module "nprod_application_gateway" {
  source = "../../../../module/azure/appgateway"

  name_prefix         = "nprod"
  location            = "UAE North"
  resource_group_name = "rg-nprod"
  subnet_id           = data.azurerm_subnet.appgateway_subnet.id
  private_ip_address  = "10.200.3.5"

  # SKU
  sku_name = "WAF_v2"
  sku_tier = "WAF_v2"

  # Autoscale
  autoscale_configuration = {
    min_capacity = 20
    max_capacity = 40
  }

  # Zones - match deployed ["1", "2", "3"] to avoid replacement
  availability_zones_enabled = true
  availability_zones         = ["1", "2"]

  # Base backend - deployed uses "10.205.1.10" (AKS LB IP)
  backend_fqdns        = []
  backend_ip_addresses = [data.azurerm_lb.aks_internal_lb.private_ip_address]
  backend_port         = 80
  backend_protocol     = "Http"
  request_timeout      = 120  # Deployed has 120, not 20

  # Use deployed probe name for default http-settings
  default_http_settings_probe_name = "http_healthsetting"
  
  # Disable default health probe since we're using http_healthsetting from extra_probes
  health_probe_enabled = false

  # Disable default http settings; using explicit extra_http_settings to avoid duplicate names
  disable_default_http_settings = true
  
  # Disable default listeners and routing rules since we're providing custom ones
  disable_default_listeners = true
  disable_default_routing_rules = true

  # Certificate reference from Key Vault
  # Use versionless_secret_id to match deployed state and allow automatic certificate renewal
  ssl_certificate_name = "star-nprd-alefed"
  key_vault_secret_id  = data.azurerm_key_vault_certificate.ssl_certificate.versionless_secret_id
  
  # Redirect config - deployed uses name "http-https" and targets "https" listener
  redirect_configuration_name = "http-https"
  redirect_target_listener_name = "https"
  
  # Global settings - deployed has request_buffering_enabled=true, response_buffering_enabled=false
  global_request_buffering_enabled = true
  global_response_buffering_enabled = false

  # All SSL certificates as currently deployed on nprod-appgw (order must match state)
  extra_ssl_certificates = [
    {
      name                = "abjadiyanprd-cert"
      key_vault_secret_id = "https://kv-global-alef.vault.azure.net:443/secrets/pfx-abjadiyanprd"
    },
    {
      name                = "star-alefed-com"
      key_vault_secret_id = data.azurerm_key_vault_certificate.star_alefed_com.versionless_secret_id
    },
    {
      name                = "star-devops-alefed"
      key_vault_secret_id = data.azurerm_key_vault_certificate.star_devops_alefed.versionless_secret_id
    },
    {
      name                = "star-int-alefed-com-devops"
      key_vault_secret_id = data.azurerm_key_vault_certificate.star_int_alefed_com_devops.versionless_secret_id
    },
    {
      name                = "star-nprd-alefed"
      key_vault_secret_id = data.azurerm_key_vault_certificate.ssl_certificate.versionless_secret_id
    },
    {
      name                = "old-alefed-com"
      key_vault_secret_id = data.azurerm_key_vault_certificate.old_alefed_com.versionless_secret_id
    },
  ]

  # Deployed extras - match Azure state
  extra_backend_pools = [
    {
      name         = "ci-nprd"
      ip_addresses = ["10.205.0.35"]
      fqdns        = []
    },
    {
      name         = "devops-backendpool"
      ip_addresses = ["10.217.1.8"]
      fqdns        = []
    },
    {
      name         = "ibdaa-nprd"
      ip_addresses = ["10.209.9.15"]
      fqdns        = []
    },
    {
      name         = "qa-backendpool"
      ip_addresses = ["10.206.1.34"]
      fqdns        = []
    },
    {
      name         = "qa-ccl-backendpool"
      ip_addresses = ["10.216.1.6"]
      fqdns        = []
    },
    {
      name         = "multi-tenant-proxy-qa-app-service"
      ip_addresses = []
      fqdns        = ["multi-tenant-proxy-qa-ccl.azurewebsites.net"]
    },
  ]

  extra_http_settings = [
    {
      name            = "ci-nprd"
      port            = 8080
      protocol        = "Http"
      request_timeout = 20
      probe_name      = "cihttps-8080"
    },
    {
      name            = "devops-http"
      port            = 80
      protocol        = "Http"
      request_timeout = 60
      probe_name      = "devops-http-health"
    },
    {
      name            = "http-settings"
      port            = 80
      protocol        = "Http"
      request_timeout = 120
      probe_name      = "http_healthsetting"
    },
    {
      name            = "ibdanprd-http-setting"
      port            = 80
      protocol        = "Http"
      request_timeout = 20
      probe_name      = "IBDAA-http_healthsetting"
    },
    {
      name            = "qa-http-setting"
      port            = 80
      protocol        = "Http"
      request_timeout = 120
      probe_name      = "qa-http-health"
    },
    {
      name                  = "ibdaanprd-https-setting"
      port                  = 443
      protocol              = "Https"
      request_timeout       = 20
      probe_name            = null
      cookie_based_affinity = "Disabled"
    },
    {
      name            = "qa-ccl-http-setting"
      port            = 80
      protocol        = "Http"
      request_timeout = 60
      probe_name      = "qa-ccl-http-health"
    },
    {
      name            = "multi-tenant-proxy-qa-ccl.azurewebsites.net-443"
      port            = 443
      protocol        = "Https"
      request_timeout = 60
      probe_name      = null
      host_name       = "multi-tenant-proxy-qa-ccl.azurewebsites.net"
    },
  ]

  extra_frontend_ports = [
    { name = "port_18000", port = 18000 },
    { name = "port_18001", port = 18001 },
    { name = "port_19000", port = 19000 },
  ]

  extra_probes = [
    {
      name                = "cihttps-8080"
      protocol            = "Http"
      host                = "10.205.0.35"
      path                = "/"
      interval            = 30
      timeout             = 30
      unhealthy_threshold = 3
      status_code_ranges  = ["200-599"]
    },
    {
      name                = "http_healthsetting"
      protocol            = "Http"
      host                = "10.205.1.10"
      path                = "/"
      interval            = 30
      timeout             = 30
      unhealthy_threshold = 3
      status_code_ranges  = ["200-600"]
    },
    {
      name                = "qa-http-health"
      protocol            = "Http"
      host                = "10.206.1.7"
      path                = "/"
      interval            = 30
      timeout             = 30
      unhealthy_threshold = 3
      status_code_ranges  = ["200-599"]
    },
    {
      name                = "IBDAA-http_healthsetting"
      protocol            = "Http"
      host                = "10.209.9.14"
      path                = "/"
      interval            = 30
      timeout             = 30
      unhealthy_threshold = 3
      status_code_ranges  = ["200-599"]
    },
    {
      name                = "devops-http-health"
      protocol            = "Http"
      host                = "10.217.1.8"
      path                = "/"
      interval            = 30
      timeout             = 30
      unhealthy_threshold = 3
      status_code_ranges  = ["200-599"]
    },
    {
      name                = "qa-ccl-http-health"
      protocol            = "Http"
      host                = "10.216.1.6"
      path                = "/healthz"
      interval            = 30
      timeout             = 30
      unhealthy_threshold = 3
      status_code_ranges  = ["200-399"]
    },
  ]

  extra_redirect_configurations = [
    {
      name                 = "http-https"
      redirect_type        = "Permanent"
      target_listener_name = "https"
      include_path         = true
      include_query_string = true
    },
    {
      name                 = "inthttpstohttps"
      redirect_type        = "Permanent"
      target_listener_name = "qa-https-private-listener"
      include_path         = true
      include_query_string = true
    },
    {
      name                 = "inthttptohttpspublic"
      redirect_type        = "Permanent"
      target_listener_name = "qa-https-listner"
      include_path         = true
      include_query_string = true
    },
    {
      name                 = "multitensnt-http-to-https"
      redirect_type        = "Permanent"
      target_listener_name = "multitenant-https"
      include_path         = true
      include_query_string = true
    },
    {
      name                 = "qaccl-redirect"
      redirect_type        = "Permanent"
      target_listener_name = "qa-ccl-file-perf-https"
      include_path         = true
      include_query_string = true
    },
    {
      name                 = "qa-ccl-skooner-http-private"
      redirect_type        = "Permanent"
      target_listener_name = "qa-ccl-skooner-https-private-listner"
      include_path         = true
      include_query_string = true
    },
    {
      name                 = "ibdanprd-private-http-routing-01"
      redirect_type        = "Permanent"
      target_listener_name = "qa-ccl-skooner-https-private-listner"
      include_path         = true
      include_query_string = true
    },
  ]

  # Extra HTTP listeners - order must match Azure state exactly
  # Azure order: public listeners first, then ci-nprd, then private listeners, then https last
  extra_http_listeners = [
    {
      name                           = "devops-http-public-listener"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["*.alefed.com", "*.devops.alefed.com"]
    },
    {
      name                           = "qa-http-public-listener"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["*.int.alefed.com"]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.qa_agw_waf.id
    },
    {
      name                           = "ibdaanprd-http-public-listner-01"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names = [
        "abjadiyat-cron-service-dev-az.abjadiyat.com",
        "abjadiyat-web-api-dev-az.abjadiyat.com",
        "abjadiyat-web-api-staging-az.abjadiyat.com",
        "api-dev-az.abjadiyat.com",
        "api-staging-az.abjadiyat.com",
      ]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.ibdaa_nprod_agw_waf.id
    },
    {
      name                           = "ibdaanprd-http-public-listner"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names = [
        "abjadiyat-web-api-dev.abjadiyat.com",
        "abjadiyat-web-api-staging.abjadiyat.com",
        "api-dev.abjadiyat.com",
        "api-staging.abjadiyat.com",
      ]
    },
    {
      name                           = "qa-ccl-file-perf"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["ccl-perf.int.alefed.com", "file-service-qa.int.alefed.com"]
    },
    {
      name                           = "multitenant-http"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["multi-tenant-proxy-qa.int.alefed.com"]
    },
    {
      name                           = "qa-ccl-http-public-listner"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["*old.alefed.com"]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.qa_ccl_agw_waf.id
    },
    {
      name                           = "qa-ccl-https-public-listner"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "old-alefed-com"
      host_names                     = ["*.old.alefed.com"]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.qa_ccl_agw_waf.id
    },
    {
      name                           = "multitenant-https"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-int-alefed-com-devops"
      host_names                     = ["multi-tenant-proxy-qa.int.alefed.com"]
    },
    {
      name                           = "qa-https-listner"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-int-alefed-com-devops"
      host_names                     = ["*.Int.alefed.com", "*.Old.alefed.com", "*.alefed.com"]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.qa_agw_waf.id
    },
    {
      name                           = "ibdaanprd-https-public-listner-01"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "abjadiyanprd-cert"
      host_names = [
        "*.abjadiyat.com",
        "abjadiyat-cron-service-dev.abjadiyat.com",
        "abjadiyat-web-api-staging.abjadiyat.com",
        "cron-service-dev.abjadiyat.com",
        "cron-service-staging.abjadiyat.com",
      ]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.ibdaa_nprod_agw_waf.id
    },
    {
      name                           = "devops-https-public-listener"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-alefed-com"
      host_names                     = ["*.devops.alefed.com", "atlantis-az.alefed.com"]
    },
    {
      name                           = "ci-nprd"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-nprd-alefed"
      host_name                      = "ci.nprd.alefed.com"  # Special case: uses host_name (singular) not host_names
      host_names                     = []
    },
    {
      name                           = "devops-http-private-listener"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["*.alefed.com", "*.devops.alefed.com"]
    },
    {
      name                           = "qa-http-private-listener"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["*.int.alefed.com"]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.qa_agw_waf.id
    },
    {
      name                           = "private-http-listener"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["*.nprd.alefed.com"]
    },
    {
      name                           = "ibdaanprd-http-private-listner-01"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names = [
        "abjadiyat-cron-service-dev-az.abjadiyat.com",
        "abjadiyat-cron-service-staging-az.abjadiyat.com",
        "cron-service-dev-az.abjadiyat.com",
        "cron-service-staging-az.abjadiyat.com",
        "skooner-az.nprd.abjadiyat.com",
      ]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.ibdaa_nprod_agw_waf.id
    },
    {
      name                           = "ibdaanprd-http-private-listner"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names = [
        "abjadiyat-cron-service-dev.abjadiyat.com",
        "abjadiyat-cron-service-staging.abjadiyat.com",
        "abjadiyat-web-api-staging.abjadiyat.com",
        "cron-service-dev.abjadiyat.com",
        "cron-service-staging.abjadiyat.com",
      ]
    },
    {
      name                           = "ibdaanprd-https-private-listner-01"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "abjadiyanprd-cert"
      host_names = [
        "*.abjadiyat.com",
        "abjadiyat-cron-service-dev-az.abjadiyat.com",
        "api-staging-az.abjadiyat.com",
        "cron-service-dev-az.abjadiyat.com",
        "cron-service-staging-az.abjadiyat.com",
      ]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.ibdaa_nprod_agw_waf.id
    },
    {
      name                           = "devops-https-private-listener"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-alefed-com"
      host_names                     = ["*.alefed.com", "*.devops.alefed.com"]
    },
    {
      name                           = "qa-ccl-file-perf-https"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-int-alefed-com-devops"
      host_names                     = ["ccl-perf.int.alefed.com", "file-service-qa.int.alefed.com"]
    },
    {
      name                           = "qa-ccl-skooner-http-private-listner"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["*old.alefed.com"]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.qa_ccl_agw_waf.id
    },
    {
      name                           = "qa-ccl-skooner-https-private-listner"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "old-alefed-com"
      host_names                     = ["old.alefed.com"]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.qa_ccl_agw_waf.id
    },
    {
      name                           = "qa-https-private-listener"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-int-alefed-com-devops"
      host_names                     = ["*.int.alefed.com"]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.qa_agw_waf.id
    },
    {
      name                           = "https"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-nprd-alefed"
      host_names                     = ["*.nprd.alefed.com"]
      firewall_policy_id             = data.azurerm_web_application_firewall_policy.nprd_agw_waf.id
    },
  ]

  # Extra probes already defined above. (Removing duplicate block.)

  # Extra request routing rules - order must match Azure state exactly
  extra_request_routing_rules = [
    {
      name                          = "http-https"
      rule_type                     = "Basic"
      http_listener_name            = "private-http-listener"
      redirect_configuration_name   = "http-https"
      priority                      = 10
    },
    {
      name                          = "inthttpstohttps"
      rule_type                     = "Basic"
      http_listener_name            = "qa-http-private-listener"
      redirect_configuration_name   = "inthttpstohttps"
      priority                      = 50
    },
    {
      name                          = "inthttptohttpspublic"
      rule_type                     = "Basic"
      http_listener_name            = "qa-http-public-listener"
      redirect_configuration_name  = "inthttptohttpspublic"
      priority                      = 2
    },
    {
      name                       = "private-http-routing-rule"
      rule_type                  = "Basic"
      http_listener_name         = "https"
      backend_address_pool_name  = "backend-pool"
      backend_http_settings_name = "http-settings"
      priority                   = 300
    },
    {
      name                       = "ci-nprd"
      rule_type                  = "Basic"
      http_listener_name         = "ci-nprd"
      backend_address_pool_name  = "ci-nprd"
      backend_http_settings_name = "ci-nprd"
      priority                   = 5
    },
    {
      name                       = "devops-public-https"
      rule_type                  = "Basic"
      http_listener_name         = "devops-https-public-listener"
      backend_address_pool_name  = "devops-backendpool"
      backend_http_settings_name = "devops-http"
      priority                   = 8
    },
    {
      name                       = "ibdanprd-private-http-routing"
      rule_type                  = "Basic"
      http_listener_name         = "ibdaanprd-http-private-listner"
      backend_address_pool_name  = "ibdaa-nprd"
      backend_http_settings_name = "ibdanprd-http-setting"
      priority                   = 215
    },
    {
      name                       = "ibdaanprd-public-rule"
      rule_type                  = "Basic"
      http_listener_name         = "ibdaanprd-http-public-listner"
      backend_address_pool_name  = "ibdaa-nprd"
      backend_http_settings_name = "ibdanprd-http-setting"
      priority                   = 210
    },
    {
      name                       = "ibdaanprd-public-rule-01"
      rule_type                  = "Basic"
      http_listener_name         = "ibdaanprd-http-public-listner-01"
      backend_address_pool_name  = "ibdaa-nprd"
      backend_http_settings_name = "ibdanprd-http-setting"
      priority                   = 205
    },
    {
      name                       = "qa-https"
      rule_type                  = "Basic"
      http_listener_name         = "qa-https-listner"
      backend_address_pool_name  = "qa-backendpool"
      backend_http_settings_name = "qa-http-setting"
      priority                   = 9
    },
    {
      name                       = "qa-private-https"
      rule_type                  = "Basic"
      http_listener_name         = "qa-https-private-listener"
      backend_address_pool_name  = "qa-backendpool"
      backend_http_settings_name = "qa-http-setting"
      priority                   = 230
    },
    {
      name                       = "ibdaanprd-private-https-routing-01"
      rule_type                  = "Basic"
      http_listener_name         = "ibdaanprd-https-private-listner-01"
      backend_address_pool_name  = "ibdaa-nprd"
      backend_http_settings_name = "ibdaanprd-https-setting"
      priority                   = 250
    },
    {
      name                       = "ibdaanprd-public-http-routing-01"
      rule_type                  = "Basic"
      http_listener_name         = "ibdaanprd-https-public-listner-01"
      backend_address_pool_name  = "ibdaa-nprd"
      backend_http_settings_name = "ibdanprd-http-setting"
      priority                   = 200
    },
    {
      name                          = "multitensnt-http-to-https"
      rule_type                     = "Basic"
      http_listener_name            = "multitenant-http"
      redirect_configuration_name   = "multitensnt-http-to-https"
      priority                      = 4
    },
    {
      name                          = "qaccl-redirect"
      rule_type                     = "Basic"
      http_listener_name            = "qa-ccl-file-perf"
      redirect_configuration_name   = "qaccl-redirect"
      priority                      = 6
    },
    {
      name                          = "qa-ccl-skooner-http-private"
      rule_type                     = "Basic"
      http_listener_name            = "qa-ccl-skooner-http-private-listner"
      redirect_configuration_name   = "qa-ccl-skooner-http-private"
      priority                      = 180
    },
    {
      name                          = "ibdanprd-private-http-routing-01"
      rule_type                     = "Basic"
      http_listener_name            = "ibdaanprd-http-private-listner-01"
      redirect_configuration_name   = "ibdanprd-private-http-routing-01"
      priority                      = 345
    },
    {
      name                       = "multitenant-https"
      rule_type                  = "Basic"
      http_listener_name         = "multitenant-https"
      backend_address_pool_name  = "multi-tenant-proxy-qa-app-service"
      backend_http_settings_name = "multi-tenant-proxy-qa-ccl.azurewebsites.net-443"
      priority                   = 7
    },
    {
      name                       = "qa-ccl"
      rule_type                  = "Basic"
      http_listener_name         = "qa-ccl-file-perf-https"
      backend_address_pool_name  = "qa-ccl-backendpool"
      backend_http_settings_name = "qa-ccl-http-setting"
      priority                   = 3
    },
    {
      name                       = "qa-ccl-skooner-https-private"
      rule_type                  = "Basic"
      http_listener_name         = "qa-ccl-skooner-https-private-listner"
      backend_address_pool_name  = "qa-ccl-backendpool"
      backend_http_settings_name = "qa-ccl-http-setting"
      priority                   = 175
    },
  ]

  waf_policy_id = module.appgw_waf_policy.waf_policy_id

  user_assigned_identity_ids = [
    data.azurerm_user_assigned_identity.agw_kv_cert.id
  ]

  # Diagnostics
  enable_diagnostic_settings = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.law_global.id

  # Tags
  tags = local.tags
}