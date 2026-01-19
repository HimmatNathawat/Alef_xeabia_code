# Reference to the shared resource group
data "azurerm_resource_group" "main" {
  name = "global-shared"
}

# Data source to reference the Key Vault
data "azurerm_key_vault" "main" {
  name                = "kv-global-alef"
  resource_group_name = "global-shared"
}

# Data source to reference the Log Analytics Workspace
data "azurerm_log_analytics_workspace" "law_global" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

# Data source to get the Pusher key from Key Vault
data "azurerm_key_vault_secret" "pusher_key" {

  name         = "pusher-webhook-key"
  key_vault_id = data.azurerm_key_vault.main.id
}

# Data source to get the Front Door header secret for QA CCL
data "azurerm_key_vault_secret" "fd_header" {
  name         = "fdHeader"
  key_vault_id = data.azurerm_key_vault.main.id
}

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
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }

  # Malicious IP addresses to block
  # Note: 50.114.128.25/32 moved to end for commonwaf policy sync
  malicious_ips_list = [
    "2.50.16.177/32", "178.128.18.97/32", "46.249.32.107/32", "3.172.18.198/32", "37.60.255.46/32", "154.12.229.4/32", "5.182.210.92/32",
    "103.121.39.54/32", "91.73.140.146/32", "51.158.26.219/32", "194.110.203.60/32", "2.50.137.38/32", "18.68.23.47/32", "46.249.33.13/32",
    "3.172.9.52/32", "184.170.242.202/32", "80.94.92.63/32", "45.12.113.218/32", "35.159.131.77/32", "163.172.158.5/32", "194.48.168.12/32",
    "51.15.228.12/32", "35.158.13.128/32", "109.199.101.42/32", "98.159.36.152/32", "45.152.182.152/32", "178.18.241.255/32", "176.204.245.27/32",
    "37.60.255.49/32", "92.119.179.93/32", "104.250.183.3/32", "46.249.33.41/32", "35.91.67.196/32", "209.126.3.69/32", "92.96.0.128/32",
    "46.249.32.149/32", "18.199.247.40/32", "86.97.161.164/32", "92.96.3.101/32", "3.77.113.202/32", "185.239.208.231/32", "149.50.211.39/32",
    "217.164.97.101/32", "194.163.170.19/32", "47.128.253.14/32", "109.199.101.43/32", "51.15.213.8/32", "144.126.148.236/32", "46.246.3.236/32",
    "92.99.101.9/32", "185.202.236.159/32", "3.140.225.46/32", "5.189.157.83/32", "216.244.74.202/32", "172.111.175.4/32", "94.59.177.101/32",
    "75.119.135.137/32", "172.105.77.78/32", "173.212.219.35/32", "51.15.243.253/32", "91.151.90.21/32", "122.161.49.254/32", "87.200.233.57/32",
    "109.199.120.14/32", "18.68.23.36/32", "94.59.234.84/32", "194.233.69.38/32", "165.22.54.16/32", "20.92.162.191/32", "194.163.187.240/32",
    "52.59.154.235/32", "45.151.253.210/32", "194.163.187.243/32", "50.114.128.25/32", "185.215.164.193/32", "117.25.38.223/32", "185.182.185.23/32", "52.224.37.188/32",
    "35.158.186.71/32", "91.151.90.22/32"
  ]

  # Targeted IP list for qa_ccl's manual block rule (where Azure expects the IP at the end)
  malicious_ips_list_qa_ccl = [
    "2.50.16.177/32", "178.128.18.97/32", "46.249.32.107/32", "3.172.18.198/32", "37.60.255.46/32", "154.12.229.4/32", "5.182.210.92/32",
    "103.121.39.54/32", "91.73.140.146/32", "51.158.26.219/32", "194.110.203.60/32", "2.50.137.38/32", "18.68.23.47/32", "46.249.33.13/32",
    "3.172.9.52/32", "184.170.242.202/32", "80.94.92.63/32", "45.12.113.218/32", "35.159.131.77/32", "163.172.158.5/32", "194.48.168.12/32",
    "51.15.228.12/32", "35.158.13.128/32", "109.199.101.42/32", "98.159.36.152/32", "45.152.182.152/32", "178.18.241.255/32", "176.204.245.27/32",
    "37.60.255.49/32", "92.119.179.93/32", "104.250.183.3/32", "46.249.33.41/32", "35.91.67.196/32", "209.126.3.69/32", "92.96.0.128/32",
    "46.249.32.149/32", "18.199.247.40/32", "86.97.161.164/32", "92.96.3.101/32", "3.77.113.202/32", "185.239.208.231/32", "149.50.211.39/32",
    "217.164.97.101/32", "194.163.170.19/32", "47.128.253.14/32", "109.199.101.43/32", "51.15.213.8/32", "144.126.148.236/32", "46.246.3.236/32",
    "92.99.101.9/32", "185.202.236.159/32", "3.140.225.46/32", "5.189.157.83/32", "216.244.74.202/32", "172.111.175.4/32", "94.59.177.101/32",
    "75.119.135.137/32", "172.105.77.78/32", "173.212.219.35/32", "51.15.243.253/32", "91.151.90.21/32", "122.161.49.254/32", "87.200.233.57/32",
    "109.199.120.14/32", "18.68.23.36/32", "94.59.234.84/32", "194.233.69.38/32", "165.22.54.16/32", "20.92.162.191/32", "194.163.187.240/32",
    "52.59.154.235/32", "45.151.253.210/32", "194.163.187.243/32", "185.215.164.193/32", "117.25.38.223/32", "185.182.185.23/32", "52.224.37.188/32",
    "35.158.186.71/32", "50.114.128.25/32", "91.151.90.22/32"
  ]



  # NAT Gateway IP addresses for RateLimitNATGateways rule
  nat_gateway_ips = [
    "2.50.16.177/32", "178.128.18.97/32", "46.249.32.107/32", "3.172.18.198/32", "37.60.255.46/32", "154.12.229.4/32", "5.182.210.92/32",
    "103.121.39.54/32", "91.73.140.146/32", "51.158.26.219/32", "194.110.203.60/32", "2.50.137.38/32", "18.68.23.47/32", "46.249.33.13/32",
    "3.172.9.52/32", "184.170.242.202/32", "80.94.92.63/32", "45.12.113.218/32", "35.159.131.77/32", "163.172.158.5/32", "194.48.168.12/32",
    "51.15.228.12/32", "35.158.13.128/32", "109.199.101.42/32", "98.159.36.152/32", "45.152.182.152/32", "178.18.241.255/32", "176.204.245.27/32",
    "37.60.255.49/32", "92.119.179.93/32", "104.250.183.3/32", "46.249.33.41/32", "35.91.67.196/32", "209.126.3.69/32", "92.96.0.128/32",
    "46.249.32.149/32", "18.199.247.40/32", "86.97.161.164/32", "92.96.3.101/32", "3.77.113.202/32", "185.239.208.231/32", "149.50.211.39/32",
    "217.164.97.101/32", "194.163.170.19/32", "47.128.253.14/32", "109.199.101.43/32", "51.15.213.8/32", "144.126.148.236/32", "46.246.3.236/32",
    "92.99.101.9/32", "185.202.236.159/32", "3.140.225.46/32", "5.189.157.83/32", "216.244.74.202/32", "172.111.175.4/32", "94.59.177.101/32",
    "75.119.135.137/32", "172.105.77.78/32", "173.212.219.35/32", "51.15.243.253/32", "91.151.90.21/32", "122.161.49.254/32", "87.200.233.57/32",
    "109.199.120.14/32", "18.68.23.36/32", "94.59.234.84/32", "194.233.69.38/32", "165.22.54.16/32", "20.92.162.191/32", "194.163.187.240/32",
    "52.59.154.235/32", "45.151.253.210/32", "194.163.187.243/32", "50.114.128.25/32", "185.215.164.193/32", "117.25.38.223/32", "185.182.185.23/32", "52.224.37.188/32",
    "35.158.186.71/32", "91.151.90.22/32",
    "192.168.13.14/32", "18.159.242.76/32", "20.46.153.234/31", "54.78.116.199/32", "172.33.63.77/32", "18.185.212.225/32", "172.34.67.163/32", "52.31.162.198/32", "172.33.79.113/32", "3.17.83.1/32", "34.247.119.190/32", "3.129.99.201/32", "13.213.87.227/32", "40.123.225.196/32", "172.34.62.192/32", "172.33.94.166/32", "40.123.224.158/32", "52.29.135.210/32", "18.216.113.95/32", "18.156.153.62/32", "13.213.96.69/32", "35.158.62.141/32", "18.197.219.227/32", "18.197.164.82/32",
    "18.191.1.196/32", "40.119.173.181/32", "172.34.87.93/32", "192.168.12.53/32",
    "3.127.99.151/32", "3.67.143.87/32", "172.32.50.238/32", "54.171.17.247/32",
    "3.29.78.197/32", "18.159.236.155/32", "54.255.10.91/32", "34.246.114.73/32"
  ]

  # Legacy structures for syncing with existing state
  managed_rules_legacy = [
    {
      type    = "DefaultRuleSet"
      version = "1.0"
      action  = "Block"
      overrides = [
        { rule_group_name = "JAVA", rules = [for id in ["944250", "944240", "944210", "944200", "944130", "944120", "944110", "944100"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "FIX", rules = [for id in ["943120", "943110", "943100"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "SQLI", rules = [for id in ["942480", "942470", "942450", "942440", "942430", "942410", "942400", "942390", "942380", "942370", "942361", "942360", "942350", "942340", "942330", "942320", "942310", "942300", "942290", "942280", "942270", "942260", "942250", "942240", "942230", "942220", "942210", "942200", "942190", "942180", "942170", "942160", "942150", "942140", "942120", "942110", "942100"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "XSS", rules = [for id in ["941350", "941340", "941330", "941320", "941310", "941300", "941290", "941280", "941270", "941260", "941250", "941240", "941230", "941220", "941210", "941200", "941190", "941180", "941170", "941160", "941150", "941140", "941130", "941120", "941110", "941101", "941100"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "PHP", rules = [for id in ["933180", "933170", "933160", "933151", "933150", "933140", "933130", "933120", "933110", "933100"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "RCE", rules = [for id in ["932180", "932171", "932170", "932160", "932150", "932140", "932130", "932120", "932115", "932110", "932105", "932100"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "RFI", rules = [for id in ["931130", "931120", "931110", "931100"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "LFI", rules = [for id in ["930130", "930120", "930110", "930100"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "PROTOCOL-ATTACK", rules = [for id in ["921151", "921160", "921150", "921140", "921130", "921120", "921110"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "MS-ThreatIntel-CVEs", rules = [for id in ["99001017", "99001016", "99001015", "99001014"] : { rule_id = id, action = "Log", enabled = false }] },
        { rule_group_name = "MS-ThreatIntel-WebShells", rules = [{ rule_id = "99005006", action = "Log", enabled = false }] }
      ]
    },
    {
      type    = "Microsoft_BotManagerRuleSet"
      version = "1.0"
      action  = "Block"
      overrides = [
        { rule_group_name = "UnknownBots", rules = [for id in ["Bot300700", "Bot300600", "Bot300500", "Bot300400", "Bot300300", "Bot300200", "Bot300100"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "GoodBots", rules = [for id in ["Bot200200", "Bot200100"] : { rule_id = id, action = "Log" }] },
        { rule_group_name = "BadBots", rules = [for id in ["Bot100200", "Bot100100"] : { rule_id = id, action = "Log" }] }
      ]
    }
  ]

  # Custom rules for ibdaaperf - synced with Azure export template
  # Export shows: SRTsignature20221116 (2), blockknownattackerips (3), blockreferer (4), blockyemen (5), ratelimitunknownips (11), sizematch (12), geomatch (13), AllowOversizedRequests (19)
  custom_rules_legacy = [
    {
      name                           = "SRTsignature20221116"
      priority                       = 2
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["//"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "QueryString", operator = "GreaterThanOrEqual", match_values = ["37"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestHeader", selector = "x-forwarded-for", operator = "GreaterThanOrEqual", negation_condition = true, match_values = ["0"], transforms = [] },
        { match_variable = "RequestHeader", selector = "cache-control", operator = "Equal", match_values = ["max-age=0"], negation_condition = false, transforms = [] },
        { match_variable = "RequestHeader", selector = "referer", operator = "EndsWith", match_values = ["*.abjadiyat.com"], negation_condition = false, transforms = [] }
      ]
    },
    {
      name                           = "blockknownattackerips"
      priority                       = 3
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      # Export shows only 35 IPs (old list, not full malicious_ips_list)
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = ["3.77.113.202/32", "185.239.208.231/32", "46.249.32.107/32", "194.163.170.19/32", "109.199.101.43/32", "51.158.26.219/32", "46.246.3.236/32", "92.99.101.9/32", "185.202.236.159/32", "5.189.157.83/32", "46.249.33.13/32", "184.170.242.202/32", "80.94.92.63/32", "45.12.113.218/32", "75.119.135.137/32", "51.15.243.253/32", "91.151.90.21/32", "194.48.168.12/32", "194.233.69.38/32", "194.163.187.240/32", "109.199.101.42/32", "98.159.36.152/32", "45.151.253.210/32", "178.18.241.255/32", "176.204.245.27/32", "194.163.187.243/32", "50.114.128.25/32", "185.215.164.193/32", "92.119.179.93/32", "185.182.185.23/32", "46.249.33.41/32", "209.126.3.69/32", "52.224.37.188/32", "46.249.32.149/32", "91.151.90.22/32", "18.199.247.40/32"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "blockreferer"
      priority                       = 4
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestHeader", selector = "referer", operator = "Contains", match_values = ["booter.pw"], transforms = ["Lowercase"], negation_condition = false }
      ]
    },
    {
      name                           = "blockyemen"
      priority                       = 5
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "GeoMatch", match_values = ["YE"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "ratelimitunknownips"
      priority                       = 11
      type                           = "RateLimitRule"
      action                         = "Log"
      enabled                        = true
      rate_limit_duration_in_minutes = 5
      rate_limit_threshold           = 3000
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = ["0.0.0.0/0"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "sizematch"
      priority                       = 12
      action                         = "Log"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestUri", operator = "GreaterThan", match_values = ["512"], negation_condition = false, transforms = [] },
        { match_variable = "RequestHeader", selector = "cookie", operator = "GreaterThan", match_values = ["4093"], negation_condition = false, transforms = [] },
        { match_variable = "QueryString", operator = "GreaterThan", match_values = ["1024"], negation_condition = false, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThan", match_values = ["8192"], negation_condition = false, transforms = [] }
      ]
    },
    {
      name                           = "geomatch"
      priority                       = 13
      action                         = "Log"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "GeoMatch", match_values = ["AE"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "AllowOversizedRequests"
      priority                       = 19
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/api/result"], negation_condition = false, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["3145728"], negation_condition = false, transforms = [] },
        { match_variable = "RequestHeader", selector = "host", operator = "Contains", match_values = ["pact-broker.nprd.alefed.com"], negation_condition = false, transforms = ["Lowercase"] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["2095104"], negation_condition = false, transforms = [] },
        { match_variable = "RequestUri", operator = "BeginsWith", match_values = ["/graphql"], negation_condition = false, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["204800"], negation_condition = false, transforms = [] }
      ]
    }
  ]

  # Custom rules for ibda_prod - synced with Azure export template
  # Export shows: SRTsignature20221116 (2), blockknownattackerips (3), blockreferer (4), blockyemen (5), ratelimitunknownips (11), sizematch (12), geomatch (13), AllowOversizedRequests (19)
  custom_rules_ibda_prod = [
    {
      name                           = "SRTsignature20221116"
      priority                       = 2
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["//"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "QueryString", operator = "GreaterThanOrEqual", match_values = ["37"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestHeader", selector = "x-forwarded-for", operator = "GreaterThanOrEqual", negation_condition = true, match_values = ["0"], transforms = [] },
        { match_variable = "RequestHeader", selector = "cache-control", operator = "Equal", match_values = ["max-age=0"], negation_condition = false, transforms = [] },
        { match_variable = "RequestHeader", selector = "referer", operator = "EndsWith", match_values = ["*.abjadiyat.com"], negation_condition = false, transforms = [] }
      ]
    },
    {
      name                           = "blockknownattackerips"
      priority                       = 3
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      # Export shows only 35 IPs (old list, not full malicious_ips_list)
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = ["3.77.113.202/32", "185.239.208.231/32", "46.249.32.107/32", "194.163.170.19/32", "109.199.101.43/32", "51.158.26.219/32", "46.246.3.236/32", "92.99.101.9/32", "185.202.236.159/32", "5.189.157.83/32", "46.249.33.13/32", "184.170.242.202/32", "80.94.92.63/32", "45.12.113.218/32", "75.119.135.137/32", "51.15.243.253/32", "91.151.90.21/32", "194.48.168.12/32", "194.233.69.38/32", "194.163.187.240/32", "109.199.101.42/32", "98.159.36.152/32", "45.151.253.210/32", "178.18.241.255/32", "176.204.245.27/32", "194.163.187.243/32", "50.114.128.25/32", "185.215.164.193/32", "92.119.179.93/32", "185.182.185.23/32", "46.249.33.41/32", "209.126.3.69/32", "52.224.37.188/32", "46.249.32.149/32", "91.151.90.22/32", "18.199.247.40/32"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "blockreferer"
      priority                       = 4
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestHeader", selector = "referer", operator = "Contains", match_values = ["booter.pw"], transforms = ["Lowercase"], negation_condition = false }
      ]
    },
    {
      name                           = "blockyemen"
      priority                       = 5
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "GeoMatch", match_values = ["YE"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "ratelimitunknownips"
      priority                       = 11
      type                           = "RateLimitRule"
      action                         = "Log"
      enabled                        = true
      rate_limit_duration_in_minutes = 5
      rate_limit_threshold           = 3000
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = ["0.0.0.0/0"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "sizematch"
      priority                       = 12
      action                         = "Log"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestUri", operator = "GreaterThan", match_values = ["512"], negation_condition = false, transforms = [] },
        { match_variable = "RequestHeader", selector = "cookie", operator = "GreaterThan", match_values = ["4093"], negation_condition = false, transforms = [] },
        { match_variable = "QueryString", operator = "GreaterThan", match_values = ["1024"], negation_condition = false, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThan", match_values = ["8192"], negation_condition = false, transforms = [] }
      ]
    },
    {
      name                           = "geomatch"
      priority                       = 13
      action                         = "Log"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "GeoMatch", match_values = ["AE"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "AllowOversizedRequests"
      priority                       = 19
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/api/result"], negation_condition = false, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["3145728"], negation_condition = false, transforms = [] },
        { match_variable = "RequestHeader", selector = "host", operator = "Contains", match_values = ["pact-broker.nprd.alefed.com"], negation_condition = false, transforms = ["Lowercase"] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["2095104"], negation_condition = false, transforms = [] },
        { match_variable = "RequestUri", operator = "BeginsWith", match_values = ["/graphql"], negation_condition = false, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["204800"], negation_condition = false, transforms = [] }
      ]
    }
  ]

  # Malicious IPs list for ibdaaperf WAF policy (from template)
  malicious_ips_list_ibdaaperf = [
    "3.77.113.202/32", "185.239.208.231/32", "46.249.32.107/32", "194.163.170.19/32",
    "109.199.101.43/32", "51.158.26.219/32", "46.246.3.236/32", "92.99.101.9/32",
    "185.202.236.159/32", "5.189.157.83/32", "46.249.33.13/32", "184.170.242.202/32",
    "80.94.92.63/32", "45.12.113.218/32", "75.119.135.137/32", "51.15.243.253/32",
    "91.151.90.21/32", "194.48.168.12/32", "194.233.69.38/32", "194.163.187.240/32",
    "109.199.101.42/32", "98.159.36.152/32", "45.151.253.210/32", "178.18.241.255/32",
    "176.204.245.27/32", "194.163.187.243/32", "50.114.128.25/32", "185.215.164.193/32",
    "92.119.179.93/32", "185.182.185.23/32", "46.249.33.41/32", "209.126.3.69/32",
    "52.224.37.188/32", "46.249.32.149/32", "91.151.90.22/32", "18.199.247.40/32"
  ]

  # Custom rules for ibdaaperf - matches template exactly
  custom_rules_ibdaaperf = [
    {
      name                           = "SRTsignature20221116"
      priority                       = 2
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["//"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "QueryString", operator = "GreaterThanOrEqual", match_values = ["37"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestHeader", selector = "x-forwarded-for", operator = "GreaterThanOrEqual", match_values = ["0"], negation_condition = true, transforms = [] },
        { match_variable = "RequestHeader", selector = "cache-control", operator = "Equal", match_values = ["max-age=0"], negation_condition = false, transforms = [] },
        { match_variable = "RequestHeader", selector = "referer", operator = "EndsWith", match_values = ["*.abjadiyat.com"], negation_condition = false, transforms = [] }
      ]
    },
    {
      name                           = "blockknownattackerips"
      priority                       = 3
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = local.malicious_ips_list_ibdaaperf, negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "blockreferer"
      priority                       = 4
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestHeader", selector = "referer", operator = "Contains", match_values = ["booter.pw"], negation_condition = false, transforms = ["Lowercase"] }
      ]
    },
    {
      name                           = "blockyemen"
      priority                       = 5
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "GeoMatch", match_values = ["YE"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "ratelimitunknownips"
      priority                       = 11
      action                         = "Log"
      type                           = "RateLimitRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 5
      rate_limit_threshold           = 3000
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = ["0.0.0.0/0"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "sizematch"
      priority                       = 12
      action                         = "Log"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestUri", operator = "GreaterThan", match_values = ["512"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestHeader", selector = "cookie", operator = "GreaterThan", match_values = ["4093"], negation_condition = false, transforms = [] },
        { match_variable = "QueryString", operator = "GreaterThan", match_values = ["1024"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThan", match_values = ["8192"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "geomatch"
      priority                       = 13
      action                         = "Log"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "GeoMatch", match_values = ["AE"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "AllowOversizedRequests"
      priority                       = 19
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/api/result"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["3145728"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestHeader", selector = "host", operator = "Contains", match_values = ["pact-broker.nprd.alefed.com"], negation_condition = false, transforms = ["Lowercase"] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["2095104"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestUri", operator = "BeginsWith", match_values = ["/graphql"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["204800"], negation_condition = false, selector = null, transforms = [] }
      ]
    }
  ]

  # QA CCL custom rules - converted from Application Gateway format to Front Door format
  # Based on qa-ccl-waf-policy/main.tf - all custom rules included
  custom_rules_qa_ccl = [
    {
      name                           = "AllowAFDHeader"
      priority                       = 1
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestHeader", selector = "fdHeader", operator = "Contains", match_values = [data.azurerm_key_vault_secret.fd_header.value], negation_condition = false, transforms = [] }
      ]
    },
    {
      name                           = "BlockKnownAttackerIPs"
      priority                       = 2
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = local.malicious_ips_list_qa_ccl, negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "SRTSignature20221116"
      priority                       = 3
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["//"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestHeader", selector = "Referer", operator = "EndsWith", match_values = ["ccl-perf.old.alefed.com", "qa.int.alefed.com", "qa-ccl.nprd.alefed.com"], negation_condition = false, transforms = [] },
        { match_variable = "QueryString", operator = "GreaterThanOrEqual", match_values = ["37"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestHeader", selector = "x-forwarded-for", operator = "Contains", match_values = ["0"], negation_condition = false, transforms = [] },
        { match_variable = "RequestHeader", selector = "cache-control", operator = "Contains", match_values = ["max-age=0"], negation_condition = false, transforms = [] }
      ]
    },
    {
      name                           = "blockReferer"
      priority                       = 4
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestHeader", selector = "referer", operator = "Contains", match_values = ["booter.pw"], negation_condition = false, transforms = ["Lowercase"] }
      ]
    },
    {
      name                           = "BlockPythonAgent"
      priority                       = 5
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestHeader", selector = "user-agent", operator = "Contains", match_values = ["python-requests/"], negation_condition = false, transforms = [] },
        { match_variable = "RequestHeader", selector = "user-agent", operator = "RegEx", match_values = ["(?i)^python-requests/2\\.32\\.\\d+$"], negation_condition = false, transforms = [] }
      ]
    },
    {
      name                           = "BlockYemen"
      priority                       = 6
      action                         = "Block"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "GeoMatch", match_values = ["YE"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "guardianblockrequestsotp"
      priority                       = 7
      action                         = "Block"
      type                           = "RateLimitRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 5
      rate_limit_threshold           = 100
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["authenticate-passwordless"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "ratelimitnatgateways"
      priority                       = 8
      action                         = "Log"
      type                           = "RateLimitRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 5
      rate_limit_threshold           = 7000
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = local.nat_gateway_ips, negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "ratelimitunknownips"
      priority                       = 9
      action                         = "Log"
      type                           = "RateLimitRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 5
      rate_limit_threshold           = 3000
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = ["0.0.0.0"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "sizematch"
      priority                       = 12
      action                         = "Log"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestUri", operator = "GreaterThan", match_values = ["512"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestHeader", selector = "cookie", operator = "GreaterThan", match_values = ["4093"], negation_condition = false, transforms = [] },
        { match_variable = "QueryString", operator = "GreaterThan", match_values = ["1024"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThan", match_values = ["8192"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "geomatch"
      priority                       = 14
      action                         = "Log"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "GeoMatch", match_values = ["AE"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "assesmentgraphqlfloat"
      priority                       = 15
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/editor", "/assessment-graphql", "/wiris-quizzes"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "Contains", match_values = ["float"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "AllowOversizedRequests"
      priority                       = 16
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/wigi-events", "/api/result", "/graphql"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThan", match_values = ["3145728"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestHeader", selector = "host", operator = "Contains", match_values = ["pact-broker.nprd.alefed.com"], negation_condition = false, transforms = ["Lowercase"] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["2095104"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestUri", operator = "BeginsWith", match_values = ["/graphql"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "GreaterThanOrEqual", match_values = ["204800"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "AllowPusher"
      priority                       = 17
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestHeader", selector = "user-agent", operator = "Contains", match_values = ["pusher-webhooks"], negation_condition = false, transforms = [] },
        { match_variable = "RequestHeader", selector = "x-pusher-key", operator = "Contains", match_values = [data.azurerm_key_vault_secret.pusher_key.value], negation_condition = false, transforms = [] }
      ]
    },
    {
      name                           = "qacclallowstring"
      priority                       = 18
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/editor", "/assessment-graphql", "/wiris-quizzes"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "Contains", match_values = ["http://www.w3.org/1998/Math/MathML"], negation_condition = false, selector = null, transforms = ["UrlDecode"] }
      ]
    },
    {
      name                           = "allowMathXml"
      priority                       = 19
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestBody", operator = "Contains", match_values = ["http://www.w3.org/1998/Math/MathML", "http://www.w3.org/TR/MathML", "http://www.w3.org/TR/MathML3"], negation_condition = false, selector = null, transforms = ["UrlDecode"] },
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/wiris-quizzes", "/editor", "/assessment-graphql"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "allownatgatewayipinheader"
      priority                       = 22
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = local.nat_gateway_ips, negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestHeader", selector = "X-Forwarded-For", operator = "Contains", match_values = ["//"], negation_condition = false, transforms = [] }
      ]
    },
    {
      name                           = "allownatgateways"
      priority                       = 23
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RemoteAddr", operator = "IPMatch", match_values = local.nat_gateway_ips, negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "MicrosoftRCEruleset1"
      priority                       = 30
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/assessment-in-class-game-aggregator", "/assessment-graphql", "/assignment-aggregator", "/graphql-gateway", "/organisation-graphql", "/admin-be/api/graphql"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "Contains", match_values = ["query", " JsonValue:query"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "FileInclusionRuleMSFT"
      priority                       = 32
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/graphql-gateway", "/data-connector/v2/api/xapi/statements", "/lps/api/section-progress/"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "Contains", match_values = ["http://alefeducation.com", "https://content.int.alefed.com", "https://content.alefed.com"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "AllowXSSMSFTrule"
      priority                       = 33
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/ai-platform/v1/farabi/helper"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "Contains", match_values = ["screenshot_base64"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "Contains", match_values = ["data:image/webp;base64"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "AllowURL"
      priority                       = 34
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/hand", "/wiris-quizzes", "/editor"], negation_condition = false, selector = null, transforms = [] }
      ]
    },
    {
      name                           = "MicrosoftRCEruleset2"
      priority                       = 35
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions = [
        { match_variable = "RequestUri", operator = "Contains", match_values = ["/lps/api/section-progress/", "/graphql-gateway"], negation_condition = false, selector = null, transforms = [] },
        { match_variable = "RequestBody", operator = "Contains", match_values = ["<em>"], negation_condition = false, selector = null, transforms = [] }
      ]
    }
  ]

  # Domain configuration for dynamic generation
  domain_configs = {
    # E2E Environment
    fs-e2e = { host_name = "fs-e2e-ext.nprd.alefed.com" }

    # Ibdaa Production
    ibda_prod = { host_name = "ibdaa.alefed.com", environment = "prod" }

    # BigData Environments
    bigdata_prod  = { host_name = "bigdata.alefed.com", environment = "prod" }
    bigdata_nprod = { host_name = "bigdata.nprd.alefed.com", environment = "nprod" }

    # QA CCL Environment
    qa_ccl = { host_name = "qa-ccl.nprd.alefed.com", environment = "qa" }
  }

  # Standard structures for all new WAF policies
  managed_rules_standard = [
    { type = "DefaultRuleSet", version = "1.0", action = "Block", overrides = [] },
    { type = "Microsoft_BotManagerRuleSet", version = "1.0", action = "Block", overrides = [] }
  ]

  custom_rules_standard = [
    {
      name                           = "GeoMatchUAE"
      priority                       = 1
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      match_conditions               = [{ match_variable = "RemoteAddr", operator = "GeoMatch", match_values = ["AE"], negation_condition = false, selector = null, transforms = [] }]
    },
    {
      name                           = "RateLimitNATGateways"
      priority                       = 2
      action                         = "Allow"
      type                           = "MatchRule"
      enabled                        = true
      rate_limit_duration_in_minutes = 1
      rate_limit_threshold           = 10
      # RateLimitNATGateways should only contain NAT gateway IPs
      match_conditions = [{ match_variable = "RemoteAddr", operator = "IPMatch", match_values = local.nat_gateway_ips, negation_condition = false, selector = null, transforms = [] }]
    }
  ]

  # Individual WAF policies for each domain (Azure Front Door limitation)
  waf_policies = {
    for domain_key, domain_config in local.domain_configs : domain_key => merge(
      {
        name                = "${replace(replace(domain_key, "_", ""), "-", "")}wafpolicy"
        resource_group_name = "global-shared"
        sku_name            = "Premium_AzureFrontDoor"
        mode                = "Prevention"
        custom_rules        = local.custom_rules_standard
        managed_rules       = local.managed_rules_standard
      },
      lookup({
        ibda_prod = {
          mode          = "Prevention"
          custom_rules  = local.custom_rules_ibda_prod
          managed_rules = local.managed_rules_legacy
        }
        qa_ccl = {
          mode          = "Prevention"
          custom_rules  = local.custom_rules_qa_ccl
          managed_rules = local.managed_rules_standard
        }
      }, domain_key, {})
    )
  }

  # Mapping of domains to origin groups for routing
  domain_to_origin_group = {
    ibda_prod     = "ibda-prod-application"
    bigdata_prod  = "bigdata-prod-application"
    bigdata_nprod = "bigdata-nprod-application"
    fs-e2e        = "ibda-static-content"
    qa_ccl        = "nprdalefed-origin-group" # qacclroute currently uses nprdalefed-origin-group in Azure
  }

  # Mapping of domains to origin keys for routing
  domain_to_origin_keys = {
    ibda_prod     = ["ibda_prod_origin"]
    bigdata_prod  = ["bigdata_prod_origin"]
    bigdata_nprod = ["bigdata_nprod_origin"]
    fs-e2e        = []              # Do not pin origins to avoid Private Link mix error for existing groups
    qa_ccl        = ["nprod_appgw"] # qacclroute uses nprdalefed-origin-group with nprod-appgw-origin
  }
}

module "waf_afd" {
  source = "../../../../module/azure/waf/afd"

  resource_group_name            = data.azurerm_resource_group.main.name
  waf_policy_name                = "commonwaf"
  malicious_ips_list             = local.malicious_ips_list
  nat_gateway_ips                = []
  unknown_ips_rate_limit         = 5000
  allowed_pusher_key             = data.azurerm_key_vault_secret.pusher_key.value
  tags                           = local.tags
  enable_rate_limit_nat_gateways = false
  enable_allow_nat_gateways      = false
  enable_rate_limit_unknown_ips  = false
  enable_geo_match_uae           = true
  priority_geo_match_uae         = 11
  geo_match_uae_action           = "Allow"
}

# WAF Policy Module for ibdaa-perf
module "waf_afd_ibdaa_perf" {
  source = "../../../../module/azure/waf/afd"

  resource_group_name    = data.azurerm_resource_group.main.name
  waf_policy_name        = "ibdaaperf"
  malicious_ips_list     = local.malicious_ips_list_ibdaaperf
  nat_gateway_ips        = []
  unknown_ips_rate_limit = 3000
  allowed_pusher_key     = data.azurerm_key_vault_secret.pusher_key.value
  mode                   = "Prevention"
  tags                   = local.tags

  enable_block_known_malicious_ips = false
  enable_block_yemen               = false
  enable_block_axios               = false
  enable_block_python_agent        = false
  enable_allow_oversized_requests  = false
  enable_allow_math_xml            = false
  enable_allow_pusher              = false
  enable_rate_limit_nat_gateways   = false
  enable_allow_nat_gateways        = false
  enable_rate_limit_unknown_ips    = false
  enable_geo_match_uae             = false

  additional_custom_rules = local.custom_rules_ibdaaperf
}

# Front Door module (Dynamic Configuration)
module "frontdoor" {
  source = "../../../../module/azure/frontdoor"

  # Basic Configuration
  resource_group_name     = data.azurerm_resource_group.main.name
  front_door_profile_name = "fd-global"
  front_door_sku_name     = "Premium_AzureFrontDoor"
  tags                    = local.tags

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
    "N-Prod-AGW" = {
      name                                                           = "N-Prod-AGW"
      load_balancing                                                 = { sample_size = 4, successful_samples_required = 3, additional_latency_in_milliseconds = 50 }
      health_probe                                                   = null
      session_affinity_state                                         = "Disabled"
      traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = 0
    }
    "nprdalefed-origin-group" = {
      name                                                           = "nprdalefed-origin-group"
      load_balancing                                                 = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
      health_probe                                                   = { path = "/", request_type = "GET", protocol = "Https", interval_in_seconds = 100 }
      session_affinity_state                                         = "Enabled"
      traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = 10
    }
    "abjadiyat-nprd-content" = {
      name                   = "abjadiyat-nprd-content"
      load_balancing         = { sample_size = 4, successful_samples_required = 3, additional_latency_in_milliseconds = 60 }
      health_probe           = { path = "/", request_type = "HEAD", protocol = "Http", interval_in_seconds = 100 }
      session_affinity_state = "Disabled"
    }
    "abjadiyat-students-webgl-staging" = {
      name           = "abjadiyat-students-webgl-staging"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
      health_probe   = { path = "/", request_type = "GET", protocol = "Https", interval_in_seconds = 100 }
    }
    "abjadiyat-teachers-webgl" = {
      name           = "abjadiyat-teachers-webgl"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
      health_probe   = { path = "/", request_type = "GET", protocol = "Https", interval_in_seconds = 100 }
    }
    "cms-staging-cloned" = {
      name           = "cms-staging-cloned"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
    }
    "cmsdevcloned" = {
      name           = "cmsdevcloned"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
    }
    "dev-nprd" = {
      name           = "dev-nprd"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
    }
    "ts-verify-jwt" = {
      name           = "ts-verify-jwt"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
      health_probe   = { path = "/", request_type = "GET", protocol = "Https", interval_in_seconds = 120 }
    }
    "ibda-nprd-application" = {
      name           = "ibda-nprd-application"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
    }
    "ibda-static-content" = {
      name           = "static-content"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
    }
    "ibda-teachers-perf" = {
      name                                                           = "ibdaa-teachers-perf"
      load_balancing                                                 = { sample_size = 4, successful_samples_required = 3, additional_latency_in_milliseconds = 50 }
      session_affinity_state                                         = "Disabled"
      traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = 0
    }
    "mediatranscoder" = {
      name           = "mediatranscoder"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
    }
    "ibda-prod-application" = {
      name           = "ibda-prod-application"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
      health_probe   = { path = "/", request_type = "GET", protocol = "Https", interval_in_seconds = 100 }
    }
    "bigdata-prod-application" = {
      name           = "bigdata-prod-application"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
      health_probe   = { path = "/", request_type = "GET", protocol = "Https", interval_in_seconds = 100 }
    }
    "bigdata-nprod-application" = {
      name           = "bigdata-nprod-application"
      load_balancing = { sample_size = 4, successful_samples_required = 2, additional_latency_in_milliseconds = 50 }
      health_probe   = { path = "/", request_type = "GET", protocol = "Https", interval_in_seconds = 100 }
    }
    "fs-verify-jwt" = {
      name                                                           = "fs-verify-jwt"
      load_balancing                                                 = { sample_size = 4, successful_samples_required = 3, additional_latency_in_milliseconds = 50 }
      health_probe                                                   = { path = "/", request_type = "HEAD", protocol = "Http", interval_in_seconds = 100 }
      session_affinity_state                                         = "Disabled"
      traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = 0
    }
    "teachersstagingclonedweb" = {
      name                                                           = "teachersstagingclonedweb"
      load_balancing                                                 = { sample_size = 4, successful_samples_required = 3, additional_latency_in_milliseconds = 50 }
      health_probe                                                   = { path = "/", request_type = "HEAD", protocol = "Http", interval_in_seconds = 100 }
      session_affinity_state                                         = "Disabled"
      traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = 0
    }
    "principal-staging-cloned" = {
      name                                                           = "principal-staging-cloned"
      load_balancing                                                 = { sample_size = 4, successful_samples_required = 3, additional_latency_in_milliseconds = 50 }
      health_probe                                                   = { path = "/", request_type = "HEAD", protocol = "Http", interval_in_seconds = 100 }
      session_affinity_state                                         = "Disabled"
      traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = 0
    }
    "principal-dev-cloned" = {
      name                                                           = "principal-dev-cloned"
      load_balancing                                                 = { sample_size = 4, successful_samples_required = 3, additional_latency_in_milliseconds = 50 }
      health_probe                                                   = { path = "/", request_type = "HEAD", protocol = "Http", interval_in_seconds = 100 }
      session_affinity_state                                         = "Disabled"
      traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = 0
    }
    "teachers-dev-cloned" = {
      name                                                           = "teachers-dev-cloned"
      load_balancing                                                 = { sample_size = 4, successful_samples_required = 3, additional_latency_in_milliseconds = 50 }
      health_probe                                                   = { path = "/", request_type = "HEAD", protocol = "Http", interval_in_seconds = 100 }
      session_affinity_state                                         = "Disabled"
      traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = 0
    }
    "staging-nprd" = {
      name                                                           = "staging-nprd"
      load_balancing                                                 = { sample_size = 4, successful_samples_required = 3, additional_latency_in_milliseconds = 50 }
      health_probe                                                   = { path = "/", request_type = "HEAD", protocol = "Http", interval_in_seconds = 100 }
      session_affinity_state                                         = "Disabled"
      traffic_restoration_time_to_healed_or_new_endpoints_in_minutes = 0
    }
  }

  # Origins Configuration
  origins = {
    nprod_agw_ip = {
      name                           = "Nprod-AGW"
      origin_group_key               = "N-Prod-AGW"
      host_name                      = "20.174.144.185"
      https_port                     = 443
      priority                       = 1
      weight                         = 1000
      certificate_name_check_enabled = false
      enabled                        = true
    }
    nprod_appgw = {
      name                           = "nprod-appgw-origin"
      origin_group_key               = "nprdalefed-origin-group"
      host_name                      = "e2eagw.nprd.alefed.com"
      https_port                     = 443
      priority                       = 1
      weight                         = 1000
      certificate_name_check_enabled = false
      enabled                        = true
    }
    ibda_prod_origin = {
      name                           = "ibda-prod-origin"
      origin_group_key               = "ibda-prod-application"
      host_name                      = "ibdaagw.alefed.com"
      https_port                     = 443
      priority                       = 1
      weight                         = 1000
      certificate_name_check_enabled = false
      enabled                        = true
    }
    bigdata_prod_origin = {
      name                           = "bigdata-prod-origin"
      origin_group_key               = "bigdata-prod-application"
      host_name                      = "bigdataprodagw.alefed.com"
      https_port                     = 443
      priority                       = 1
      weight                         = 1000
      certificate_name_check_enabled = false
      enabled                        = true
    }
    bigdata_nprod_origin = {
      name                           = "bigdata-nprod-origin"
      origin_group_key               = "bigdata-nprod-application"
      host_name                      = "bigdatanprodagw.nprd.alefed.com"
      https_port                     = 443
      priority                       = 1
      weight                         = 1000
      certificate_name_check_enabled = false
      enabled                        = true
    }
  }

  # Endpoints Configuration 
  endpoints = {
    global           = { name = "global-endpoint-gtesbxhhwa8ewab", enabled = true }
    qa               = { name = "qa-hheqh3afg3dma7ba", enabled = true }
    qa_ccl           = { name = "qa-ccl", enabled = true, tags = {} }
    test_cjbac       = { name = "test-cjbac9akdb4c6f8", enabled = true }
    fd_global_legacy = { name = "fd-global-endpoint", enabled = true }
  }

  # Rule Sets Configuration
  rule_sets = {
    IBDAANPRDRoutingRule = {
      name = "IBDAANPRDRoutingRule"
      rules = {
        stagingcmsredirectindex = {
          name              = "stagingcmsredirectindex"
          priority          = 707
          behavior_on_match = "Continue"
          conditions = [
            {
              host_name_condition = {
                operator         = "Equal"
                match_values     = ["cms-staging.abjadiyat.com"]
                negate_condition = false
                transforms       = []
              }
            },
            {
              url_path_condition = {
                operator         = "BeginsWith"
                match_values     = ["/"]
                negate_condition = false
                transforms       = []
              }
            },
            {
              url_path_condition = {
                operator         = "Contains"
                match_values     = ["."]
                negate_condition = true
                transforms       = []
              }
            }
          ]
          actions = {
            url_rewrite_action = {
              source_pattern          = "/"
              destination             = "/index.html"
              preserve_unmatched_path = false
            }
          }
        }
        stagingprincipalredirectindex = {
          name              = "stagingprincipalredirectindex"
          priority          = 714
          behavior_on_match = "Continue"
          conditions = [
            {
              host_name_condition = {
                operator         = "Equal"
                match_values     = ["principal-staging.abjadiyat.com"]
                negate_condition = false
                transforms       = []
              }
            },
            {
              url_path_condition = {
                operator         = "BeginsWith"
                match_values     = ["/"]
                negate_condition = false
                transforms       = []
              }
            },
            {
              url_path_condition = {
                operator         = "Contains"
                match_values     = ["."]
                negate_condition = true
                transforms       = []
              }
            }
          ]
          actions = {
            url_rewrite_action = {
              source_pattern          = "/"
              destination             = "/index.html"
              preserve_unmatched_path = false
            }
          }
        }
        stagingteachersredirectindex = {
          name              = "stagingteachersredirectindex"
          priority          = 101
          behavior_on_match = "Continue"
          conditions = [
            {
              host_name_condition = {
                operator         = "Equal"
                match_values     = ["teachers-staging.abjadiyat.com"]
                negate_condition = false
                transforms       = []
              }
            },
            {
              url_path_condition = {
                operator         = "BeginsWith"
                match_values     = ["/"]
                negate_condition = false
                transforms       = []
              }
            },
            {
              url_path_condition = {
                operator         = "Contains"
                match_values     = ["."]
                negate_condition = true
                transforms       = []
              }
            }
          ]
          actions = {
            url_rewrite_action = {
              source_pattern          = "/"
              destination             = "/index.html"
              preserve_unmatched_path = false
            }
          }
        }
        cmsstagingcloned = {
          name              = "cmsstagingcloned"
          priority          = 600
          behavior_on_match = "Continue"
          conditions = [
            {
              request_uri_condition = {
                operator         = "Contains"
                match_values     = ["https://cms-staging.abjadiyat.com/"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "HttpsOnly"
              compression_enabled = false
              origin_group_key    = "cms-staging-cloned"
              cache_behavior      = "Disabled"
            }
          }
        }
        cmsdevcloned = {
          name              = "cmsdevcloned"
          priority          = 717
          behavior_on_match = "Continue"
          conditions = [
            {
              request_uri_condition = {
                operator         = "Equal"
                match_values     = ["cms-dev-az.abjadiyat.com"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "HttpsOnly"
              compression_enabled = false
              origin_group_key    = "cmsdevcloned"
              cache_behavior      = "Disabled"
            }
          }
        }
        principalstagingclone = {
          name              = "principalstagingclone"
          priority          = 708
          behavior_on_match = "Continue"
          conditions = [
            {
              request_uri_condition = {
                operator         = "Contains"
                match_values     = ["https://principal-staging.abjadiyat.com/"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "HttpsOnly"
              compression_enabled = false
              origin_group_key    = "principal-staging-cloned"
              cache_behavior      = "Disabled"
            }
          }
        }
        principaldevcloned = {
          name              = "principaldevcloned"
          priority          = 716
          behavior_on_match = "Continue"
          conditions = [
            {
              request_uri_condition = {
                operator         = "Equal"
                match_values     = ["principal-dev-az.abjadiyat.com"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "HttpsOnly"
              compression_enabled = false
              origin_group_key    = "principal-dev-cloned"
              cache_behavior      = "Disabled"
            }
          }
        }
        teachersstaging = {
          name              = "teachersstaging"
          priority          = 100
          behavior_on_match = "Continue"
          conditions = [
            {
              request_uri_condition = {
                operator         = "Contains"
                match_values     = ["https://teachers-staging.abjadiyat.com/"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "HttpsOnly"
              compression_enabled = false
              origin_group_key    = "teachersstagingclonedweb"
              cache_behavior      = "Disabled"
            }
          }
        }
        teachersdevcloned = {
          name              = "teachersdevcloned"
          priority          = 719
          behavior_on_match = "Continue"
          conditions = [
            {
              request_uri_condition = {
                operator         = "Equal"
                match_values     = ["teachers-dev-az.abjadiyat.com"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "HttpsOnly"
              compression_enabled = false
              origin_group_key    = "teachers-dev-cloned"
              cache_behavior      = "Disabled"
            }
          }
        }
        stagingnprd = {
          name              = "stagingnprd"
          priority          = 718
          behavior_on_match = "Continue"
          conditions = [
            {
              request_uri_condition = {
                operator         = "Equal"
                match_values     = ["staging-az.abjadiyat.com", "staging-nprd-az.abjadiyat.com"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "HttpsOnly"
              compression_enabled = false
              origin_group_key    = "staging-nprd"
              cache_behavior      = "Disabled"
            }
          }
        }
        devnprd = {
          name              = "devnprd"
          priority          = 715
          behavior_on_match = "Continue"
          conditions = [
            {
              request_uri_condition = {
                operator         = "Equal"
                match_values     = ["dev-nprd-az.abjadiyat.com"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "HttpsOnly"
              compression_enabled = false
              origin_group_key    = "dev-nprd"
              cache_behavior      = "Disabled"
            }
          }
        }
      }
    }
    appgwtheader = {
      name = "appgwtheader"
      rules = {
        appgwt = {
          name              = "appgwt"
          priority          = 100
          behavior_on_match = "Continue"
          conditions = [
            {
              host_name_condition = {
                operator         = "Equal"
                match_values     = ["qa-az.int.alefed.com", "*.alefed.com"]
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
                value         = "c89dyunbfff9872d"
              }
            ]
          }
        }
      }
    }
    checkForSAS = {
      name = "checkForSAS"
      rules = {
        checkForSAS = {
          name              = "checkForSAS"
          priority          = 100
          behavior_on_match = "Stop"
          conditions = [
            {
              query_string_condition = {
                operator         = "Contains"
                match_values     = ["sv", "st"]
                negate_condition = true
                transforms       = ["Lowercase"]
              }
            }
          ]
          actions = {
            url_redirect_action = {
              redirect_type        = "Found"
              destination_hostname = ""
              destination_path     = "/data/ccl/{url_path:seg4:99}"
              query_string         = ""
              destination_fragment = ""
            }
          }
        }
      }
    }
    checkIfStreaming = {
      name = "checkIfStreaming"
      rules = {
        checkIfStreaming = {
          name              = "checkIfStreaming"
          priority          = 100
          behavior_on_match = "Stop"
          conditions = [
            {
              query_string_condition = {
                operator         = "Contains"
                match_values     = ["sv", "sig", "sp", "se", "st"]
                negate_condition = true
                transforms       = ["Lowercase"]
              }
            }
          ]
          actions = {
            url_rewrite_action = {
              source_pattern          = "/alef-qa-content/data/content/ccl/"
              destination             = "/data/ccl/"
              preserve_unmatched_path = true
            }
          }
        }
      }
    }
    corsglobal = {
      name = "corsglobal"
      rules = {
        corsglobal = {
          name              = "corsglobal"
          priority          = 100
          behavior_on_match = "Stop"
          conditions        = []
          actions = {
            response_header_actions = [
              {
                header_action = "Overwrite"
                header_name   = "Access-Control-Allow-Origin"
                value         = "http://127.0.0.1:5500"
              },
              {
                header_action = "Overwrite"
                header_name   = "Access-Control-Allow-Credentials"
                value         = "true"
              },
              {
                header_action = "Overwrite"
                header_name   = "Access-Control-Allow-Headers"
                value         = "*"
              },
              {
                header_action = "Overwrite"
                header_name   = "Access-Control-Allow-Methods"
                value         = "GET, OPTIONS"
              },
              {
                header_action = "Overwrite"
                header_name   = "Access-Control-Expose-Headers"
                value         = "*"
              }
            ]
          }
        }
      }
    }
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
                match_values     = ["demo.alefed.com", "*.alefed.com"]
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
    ibdaanprdcontent = {
      name = "ibdaanprdcontent"
      rules = {
        ibdaanprdcontentstaging = {
          name              = "ibdaanprdcontentstaging"
          priority          = 100
          behavior_on_match = "Continue"
          conditions = [
            {
              url_path_condition = {
                operator         = "Contains"
                match_values     = ["/Games+Path+Icons/"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            response_header_actions = [
              {
                header_action = "Append"
                header_name   = "x-afd-diag"
                value         = "GamesRewriteMatched"
              }
            ]
            url_rewrite_action = {
              source_pattern          = "/Content_Thumbnails/Games+Path+Icons/"
              destination             = "/Content_Thumbnails/Games%20Path%20Icons/"
              preserve_unmatched_path = true
            }
          }
        }
        replaceplussymbol = {
          name              = "replaceplussymbol"
          priority          = 0
          behavior_on_match = "Continue"
          conditions = [
            {
              url_path_condition = {
                operator         = "Contains"
                match_values     = ["+"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            url_rewrite_action = {
              source_pattern          = "/{*path}"
              destination             = "/{path:+=%20}"
              preserve_unmatched_path = true
            }
            response_header_actions = [
              {
                header_action = "Append"
                header_name   = "x-afd-diag-plus"
                value         = "plusmatched"
              }
            ]
          }
        }
      }
    }
    jwtverification = {
      name = "jwtverification"
      rules = {
        staticfile = {
          name              = "staticfile"
          priority          = 0
          behavior_on_match = "Stop"
          conditions = [
            {
              request_header_condition = {
                header_name      = "x-jwt-auth"
                operator         = "Equal"
                match_values     = ["validated"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol           = "HttpsOnly"
              compression_enabled           = true
              origin_group_key              = "ibda-static-content"
              cache_behavior                = "OverrideAlways"
              cache_duration                = "00:05:00"
              query_string_caching_behavior = "UseQueryString"
            }
          }
        }
      }
    }
    newjwt = {
      name = "newjwt"
      rules = {
        checkIfSas = {
          name              = "checkIfSas"
          priority          = 200
          behavior_on_match = "Stop"
          conditions = [
            {
              query_string_condition = {
                operator         = "Contains"
                match_values     = ["sv", "st"]
                negate_condition = true
                transforms       = []
              }
            },
            {
              request_uri_condition = {
                operator         = "BeginsWith"
                match_values     = ["/alef-qa-content/data/content/ccl/"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "MatchRequest"
              compression_enabled = false
              origin_group_key    = "fs-verify-jwt"
              cache_behavior      = "Disabled"
            }
          }
        }
        checkValdate = {
          name              = "checkValdate"
          priority          = 100
          behavior_on_match = "Continue"
          conditions = [
            {
              request_header_condition = {
                header_name      = "x-jwt-auth"
                operator         = "Equal"
                match_values     = ["validated"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol           = "MatchRequest"
              compression_enabled           = true
              origin_group_key              = "ibda-static-content"
              cache_behavior                = "OverrideAlways"
              cache_duration                = "00:05:00"
              query_string_caching_behavior = "UseQueryString"
            }
          }
        }
      }
    }
    staticcontentcachetime = {
      name = "staticcontentcachetime"
      rules = {
        staticcontentcachetime = {
          name              = "staticcontentcachetime"
          priority          = 100
          behavior_on_match = "Stop"
          conditions        = []
          actions = {
            route_configuration_override_action = {
              forwarding_protocol           = "MatchRequest"
              compression_enabled           = true
              origin_group_key              = "ibda-static-content"
              cache_behavior                = "OverrideAlways"
              cache_duration                = "00:01:00"
              query_string_caching_behavior = "IgnoreQueryString"
            }
          }
        }
      }
    }
    testschools = {
      name = "testschools"
      rules = {
        AddHeader = {
          name              = "AddHeader"
          priority          = 100
          behavior_on_match = "Continue"
          conditions        = []
          actions = {
            request_header_actions = [
              {
                header_action = "Append"
                header_name   = "FunHeader"
                value         = "true"
              }
            ]
          }
        }
      }
    }
    webglruleset = {
      name = "webglruleset"
      rules = {
        CORS = {
          name              = "CORS"
          priority          = 102
          behavior_on_match = "Continue"
          conditions = [
            {
              request_header_condition = {
                header_name      = "Origin"
                operator         = "Equal"
                match_values     = ["https://teachers-staging.abjadiyat.com"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            response_header_actions = [
              {
                header_action = "Overwrite"
                header_name   = "Access-Control-Allow-Origin"
                value         = "https://teachers-staging.abjadiyat.com"
              }
            ]
          }
        }
        stagingstudentswebglredirectindex = {
          name              = "stagingstudentswebglredirectindex"
          priority          = 104
          behavior_on_match = "Continue"
          conditions = [
            {
              host_name_condition = {
                operator         = "Equal"
                match_values     = ["students-staging-az.abjadiyat.com", "students-staging.abjadiyat.com"]
                negate_condition = false
                transforms       = []
              }
            },
            {
              url_path_condition = {
                operator         = "BeginsWith"
                match_values     = ["/"]
                negate_condition = false
                transforms       = []
              }
            },
            {
              url_path_condition = {
                operator         = "Contains"
                match_values     = ["."]
                negate_condition = true
                transforms       = []
              }
            }
          ]
          actions = {
            url_rewrite_action = {
              source_pattern          = "/"
              destination             = "/index.html"
              preserve_unmatched_path = false
            }
          }
        }
        studentstagingwebgl = {
          name              = "studentstagingwebgl"
          priority          = 103
          behavior_on_match = "Continue"
          conditions = [
            {
              request_uri_condition = {
                operator         = "Contains"
                match_values     = ["https://students-staging-az.abjadiyat.com/", "https://students-staging.abjadiyat.com/"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "HttpsOnly"
              compression_enabled = false
              origin_group_key    = "abjadiyat-students-webgl-staging"
              cache_behavior      = "Disabled"
            }
          }
        }
        stagingwebgl = {
          name              = "stagingwebgl"
          priority          = 100
          behavior_on_match = "Continue"
          conditions = [
            {
              request_uri_condition = {
                operator         = "Contains"
                match_values     = ["https://teachers-nprd-webgl-az.abjadiyat.com/", "https://teachers-nprd-webgl.abjadiyat.com/"]
                negate_condition = false
                transforms       = []
              }
            }
          ]
          actions = {
            route_configuration_override_action = {
              forwarding_protocol = "HttpsOnly"
              compression_enabled = false
              origin_group_key    = "abjadiyat-teachers-webgl"
              cache_behavior      = "Disabled"
            }
          }
        }
      }
    }
  }

  # Custom Domains Configuration
  custom_domains = merge(
    {
      for domain_key, domain_config in local.domain_configs : domain_key => {
        name      = "${replace(replace(domain_key, "_", ""), "-", "")}customdomain"
        host_name = domain_config.host_name
        tls = {
          certificate_type    = "ManagedCertificate"
          minimum_tls_version = "TLS12"
        }
      }
    },
    # QA CCL custom domains (managed manually, imported to match Azure state)
    {
      ccl_perf_int_alefed_com = {
        name        = "ccl-perf-int-alefed-com-809f"
        host_name   = "ccl-perf.int.alefed.com"
        dns_zone_id = "/subscriptions/f5e641ef-308f-4c55-b069-1a5b10733fc6/resourceGroups/global-shared/providers/Microsoft.Network/dnsZones/int.alefed.com"
        tls = {
          certificate_type    = "ManagedCertificate"
          minimum_tls_version = "TLS12"
        }
      }
      file_service_qa_int_alefed_com = {
        name      = "file-service-qa-int-alefed-com-e1a3"
        host_name = "file-service-qa.int.alefed.com"
        tls = {
          certificate_type    = "CustomerCertificate"
          minimum_tls_version = "TLS12"
        }
      }
      multi_tenant_proxy_qa_int_alefed_com = {
        name        = "multi-tenant-proxy-qa-int-alefed-com-842d"
        host_name   = "multi-tenant-proxy-qa.int.alefed.com"
        dns_zone_id = "/subscriptions/f5e641ef-308f-4c55-b069-1a5b10733fc6/resourceGroups/global-shared/providers/Microsoft.Network/dnsZones/int.alefed.com"
        tls = {
          certificate_type    = "ManagedCertificate"
          minimum_tls_version = "TLS12"
        }
      }
      static_content_qa_int_alefed_com = {
        name        = "static-content-qa-int-alefed-com-a0f6"
        host_name   = "static-content-qa.int.alefed.com"
        dns_zone_id = "/subscriptions/f5e641ef-308f-4c55-b069-1a5b10733fc6/resourceGroups/global-shared/providers/Microsoft.Network/dnsZones/int.alefed.com"
        tls = {
          certificate_type    = "ManagedCertificate"
          minimum_tls_version = "TLS12"
        }
      }
    }
  )

  # Dynamic routes generation
  routes = merge(
    {
      "abjadiyat-content-de" = {
        name                   = "abjadiyat-content-de"
        endpoint_key           = "global"
        origin_group_key       = "abjadiyat-nprd-content"
        origin_keys            = [] # Do not pin origins to avoid Private Link mix error
        custom_domain_keys     = []
        supported_protocols    = ["Http", "Https"]
        patterns_to_match      = ["/*"]
        forwarding_protocol    = "HttpsOnly"
        link_to_default_domain = true
        https_redirect_enabled = true
        enabled                = true
      }
    },
    # QA CCL endpoint routes
    {
      "ccl-perf-fileservice" = {
        name                   = "ccl-perf-fileservice"
        endpoint_key           = "qa_ccl"
        origin_group_key       = "N-Prod-AGW"
        origin_keys            = [] # No origin IDs pinned in Azure
        custom_domain_keys     = ["ccl_perf_int_alefed_com", "file_service_qa_int_alefed_com"]
        supported_protocols    = ["Http", "Https"]
        patterns_to_match      = ["/*"]
        forwarding_protocol    = "HttpsOnly"
        link_to_default_domain = false
        https_redirect_enabled = true
        enabled                = true
        rule_set_names         = []
      }
      "multitenant-proxy" = {
        name                   = "multitenant-proxy"
        endpoint_key           = "qa_ccl"
        origin_group_key       = "N-Prod-AGW"
        origin_keys            = [] # No origin IDs pinned in Azure
        custom_domain_keys     = ["multi_tenant_proxy_qa_int_alefed_com"]
        supported_protocols    = ["Https"]
        patterns_to_match      = ["/*"]
        forwarding_protocol    = "HttpsOnly"
        link_to_default_domain = false
        https_redirect_enabled = true
        enabled                = true
        rule_set_names         = []
      }
      "static-qa-ccl" = {
        name                   = "static-qa-ccl"
        endpoint_key           = "qa_ccl"
        origin_group_key       = "ibda-static-content"
        origin_keys            = []
        custom_domain_keys     = ["static_content_qa_int_alefed_com"]
        supported_protocols    = ["Http", "Https"]
        patterns_to_match      = ["/*"]
        forwarding_protocol    = "HttpsOnly"
        link_to_default_domain = false
        https_redirect_enabled = true
        enabled                = true
        rule_set_names         = []
      }
    },
    # Default routes for other domains
    {
      for domain_key, domain_config in local.domain_configs : domain_key => {
        name                   = "${replace(replace(domain_key, "_", ""), "-", "")}route"
        endpoint_key           = domain_key == "fs-e2e" ? "fd_global_legacy" : "global"
        origin_group_key       = lookup(local.domain_to_origin_group, domain_key, "N-Prod-AGW")
        origin_keys            = lookup(local.domain_to_origin_keys, domain_key, ["nprod_agw_ip"])
        custom_domain_keys     = [domain_key]
        supported_protocols    = ["Http", "Https"]
        patterns_to_match      = ["/*"]
        forwarding_protocol    = "MatchRequest"
        link_to_default_domain = false
        https_redirect_enabled = true
        enabled                = true
        rule_set_names         = []
      }
    }
  )

  security_policies = {
    for domain_key, domain_config in local.domain_configs : domain_key => {
      # For ibda_prod, use the existing portal name "ibdaa-prod-policy" to sync with Azure state
      name = domain_key == "ibda_prod" ? "ibdaa-prod-policy" : "${replace(replace(domain_key, "_", ""), "-", "")}securitypolicy"
      # Use the firewall policy from module.waf_policies
      waf_policy_id      = module.waf_policies[domain_key].waf_policy_id
      custom_domain_keys = [domain_key]
    }
    if contains(try(keys(module.waf_policies), []), domain_key) && domain_key != "ibda_prod" && domain_key != "qa_ccl"
  }

  # Diagnostic Settings Configuration
  enable_diagnostic_settings = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.law_global.id
  diagnostic_log_categories = [
    "FrontDoorAccessLog",
    "FrontDoorHealthProbeLog",
    "FrontDoorWebApplicationFirewallLog"
  ]

  depends_on = [module.waf_afd]
}

# Individual WAF policies for each domain - using module calls
module "waf_policies" {
  source   = "../../../../module/azure/waf/afd"
  for_each = local.waf_policies

  waf_policy_name                  = each.value.name
  resource_group_name              = each.value.resource_group_name
  mode                             = each.value.mode
  tags                             = {}
  enable_block_known_malicious_ips = false
  enable_block_yemen               = false
  enable_block_axios               = false
  enable_block_python_agent        = false
  enable_allow_oversized_requests  = false
  enable_allow_math_xml            = false
  enable_allow_pusher              = false
  enable_rate_limit_nat_gateways   = false
  enable_allow_nat_gateways        = false
  enable_rate_limit_unknown_ips    = false
  enable_geo_match_uae             = false

  # Pass custom rules and managed rules from local configuration
  additional_custom_rules = each.value.custom_rules
  managed_rules           = each.value.managed_rules

  # These are not used but required by module
  malicious_ips_list     = []
  nat_gateway_ips        = []
  unknown_ips_rate_limit = 5000
  allowed_pusher_key     = ""
}
