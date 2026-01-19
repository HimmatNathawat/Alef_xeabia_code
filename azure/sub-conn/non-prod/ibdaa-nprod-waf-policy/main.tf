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
    BIA         = "Medium"
    Build       = "IAC"
    Created     = "2026-01-12"
    CrownJewel  = "Yes"
    Data        = "Non-PII"
    Environment = "Non-Production"
    ModifiedBy  = "OpenTofu"
    Owner       = "operations"
    Purpose     = "connectivity-infrastructure"
  }

  blocked_attacker_ips = [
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

resource "azurerm_web_application_firewall_policy" "waf_policy" {
  name                = "ibdaa-nprod-agw-waf"
  resource_group_name = "rg-nprod"
  location            = "uaenorth"
  tags                = local.tags

  policy_settings {
    enabled                                   = true
    mode                                      = "Prevention"
    request_body_check                        = true
    request_body_enforcement                  = true
    file_upload_enforcement                   = false
    file_upload_limit_in_mb                   = 1024
    max_request_body_size_in_kb               = 1024
    request_body_inspect_limit_in_kb          = 1024
    js_challenge_cookie_expiration_in_minutes = 30
  }

  managed_rules {
    managed_rule_set {
      type    = "Microsoft_DefaultRuleSet"
      version = "2.1"

      # Rule Group Overrides for Anomaly Scoring
      # All rules set to "Log" for anomaly scoring mode
      rule_group_override {
        rule_group_name = "NODEJS"
        rule {
          id      = "934100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "General"
        rule {
          id      = "200003"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "200002"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "PROTOCOL-ENFORCEMENT"
        rule {
          id      = "920500"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920181"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920480"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920470"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920450"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920440"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920430"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920420"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920350"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920341"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920340"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920330"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920320"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920311"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920310"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920300"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920290"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920280"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920271"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920270"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920260"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920240"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920230"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920220"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920210"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920201"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920200"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920190"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920180"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920171"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920170"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920160"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920121"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920120"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "920100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "METHOD-ENFORCEMENT"
        rule {
          id      = "911100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "JAVA"
        rule {
          id      = "944250"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "944240"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "944210"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "944200"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "944130"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "944120"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "944110"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "944100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "FIX"
        rule {
          id      = "943120"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "943110"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "943100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "SQLI"
        rule {
          id      = "942510"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942500"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942480"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942470"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942450"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942440"
          action  = "Log"
          enabled = false
        }
        rule {
          id      = "942430"
          action  = "Log"
          enabled = false
        }
        rule {
          id      = "942410"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942400"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942390"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942380"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942370"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942361"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942360"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942350"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942340"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942330"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942320"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942310"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942300"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942290"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942280"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942270"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942260"
          action  = "Log"
          enabled = false
        }
        rule {
          id      = "942250"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942240"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942230"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942220"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942210"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942200"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942190"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942180"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942170"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942160"
          action  = "Log"
          enabled = false
        }
        rule {
          id      = "942140"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942120"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "942110"
          action  = "Log"
          enabled = false
        }
        rule {
          id      = "942100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "XSS"
        rule {
          id      = "941380"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941370"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941360"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941350"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941340"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941330"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941320"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941310"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941300"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941290"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941280"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941270"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941260"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941250"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941240"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941230"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941220"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941210"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941200"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941190"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941180"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941170"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941160"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941150"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941140"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941130"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941120"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941110"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941101"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "941100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "PHP"
        rule {
          id      = "933210"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933200"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933180"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933170"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933160"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933151"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933150"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933140"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933130"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933120"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933110"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "933100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "RCE"
        rule {
          id      = "932180"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932171"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932170"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932160"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932150"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932140"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932130"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932120"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932115"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932110"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932105"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "932100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "RFI"
        rule {
          id      = "931130"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "931120"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "931110"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "931100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "LFI"
        rule {
          id      = "930130"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "930120"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "930110"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "930100"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "PROTOCOL-ATTACK"
        rule {
          id      = "921200"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "921190"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "921151"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "921160"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "921150"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "921140"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "921130"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "921120"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "921110"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "MS-ThreatIntel-CVEs"
        rule {
          id      = "99001017"
          action  = "Log"
          enabled = false
        }
        rule {
          id      = "99001016"
          action  = "Log"
          enabled = false
        }
        rule {
          id      = "99001015"
          action  = "Log"
          enabled = false
        }
        rule {
          id      = "99001014"
          action  = "Log"
          enabled = false
        }
        rule {
          id      = "99001013"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001012"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001011"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001010"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001009"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001008"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001007"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001006"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001005"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001004"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001003"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001002"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99001001"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "MS-ThreatIntel-SQLI"
        rule {
          id      = "99031004"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99031003"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99031002"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99031001"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "MS-ThreatIntel-AppSec"
        rule {
          id      = "99030002"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99030001"
          action  = "Log"
          enabled = true
        }
      }

      rule_group_override {
        rule_group_name = "MS-ThreatIntel-WebShells"
        rule {
          id      = "99005006"
          action  = "Log"
          enabled = false
        }
        rule {
          id      = "99005005"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99005004"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99005003"
          action  = "Log"
          enabled = true
        }
        rule {
          id      = "99005002"
          action  = "Log"
          enabled = true
        }
      }
    }
  }

  custom_rules {
    name      = "SRTsignature20221116"
    priority  = 2
    rule_type = "MatchRule"
    action    = "Block"

    match_conditions {
      match_variables {
        variable_name = "RequestUri"
      }
      operator           = "Contains"
      negation_condition = false
      match_values       = ["//"]
    }

    match_conditions {
      match_variables {
        variable_name = "QueryString"
      }
      operator           = "GreaterThanOrEqual"
      negation_condition = false
      match_values       = ["37"]
    }

    match_conditions {
      match_variables {
        variable_name = "RequestHeaders"
        selector      = "x-forwarded-for"
      }
      operator           = "Contains"
      negation_condition = true
      match_values       = ["0"]
    }

    match_conditions {
      match_variables {
        variable_name = "RequestHeaders"
        selector      = "cache-control"
      }
      operator           = "Contains"
      negation_condition = false
      match_values       = ["max-age=0"]
    }

    match_conditions {
      match_variables {
        variable_name = "RequestHeaders"
        selector      = "referer"
      }
      operator           = "EndsWith"
      negation_condition = false
      match_values       = ["ccl-perf.old.alefed.com", "*.abjadiyat.com", "ibdaa.int.alefed.com"]
    }
  }

  custom_rules {
    name      = "blockknownattackerips"
    priority  = 3
    rule_type = "MatchRule"
    action    = "Block"

    match_conditions {
      match_variables {
        variable_name = "RemoteAddr"
      }
      operator           = "IPMatch"
      negation_condition = false
      match_values       = local.blocked_attacker_ips
    }
  }

  custom_rules {
    name      = "blockreferer"
    priority  = 4
    rule_type = "MatchRule"
    action    = "Block"

    match_conditions {
      match_variables {
        variable_name = "RequestHeaders"
        selector      = "referer"
      }
      operator           = "Contains"
      negation_condition = false
      match_values       = ["booter.pw"]
      transforms         = ["Lowercase"]
    }
  }

  custom_rules {
    name      = "blockyemen"
    priority  = 5
    rule_type = "MatchRule"
    action    = "Block"

    match_conditions {
      match_variables {
        variable_name = "RemoteAddr"
      }
      operator           = "GeoMatch"
      negation_condition = false
      match_values       = ["YE"]
    }
  }

  custom_rules {
    name                 = "ratelimitunknownips"
    priority             = 11
    rule_type            = "RateLimitRule"
    rate_limit_duration  = "FiveMins"
    rate_limit_threshold = 3000
    action               = "Log"

    match_conditions {
      match_variables {
        variable_name = "RemoteAddr"
      }
      operator           = "IPMatch"
      negation_condition = false
      match_values       = ["0.0.0.0/0"]
    }

    group_rate_limit_by = "ClientAddr"
  }

  custom_rules {
    name      = "sizematch"
    priority  = 12
    rule_type = "MatchRule"
    action    = "Log"

    match_conditions {
      match_variables {
        variable_name = "RequestUri"
      }
      operator           = "GreaterThan"
      negation_condition = false
      match_values       = ["512"]
    }

    match_conditions {
      match_variables {
        variable_name = "RequestHeaders"
        selector      = "cookie"
      }
      operator           = "GreaterThan"
      negation_condition = false
      match_values       = ["4093"]
    }

    match_conditions {
      match_variables {
        variable_name = "QueryString"
      }
      operator           = "GreaterThan"
      negation_condition = false
      match_values       = ["1024"]
    }

    match_conditions {
      match_variables {
        variable_name = "RequestBody"
      }
      operator           = "GreaterThan"
      negation_condition = false
      match_values       = ["8192"]
    }
  }

  custom_rules {
    name      = "geomatch"
    priority  = 13
    rule_type = "MatchRule"
    action    = "Log"

    match_conditions {
      match_variables {
        variable_name = "RemoteAddr"
      }
      operator           = "GeoMatch"
      negation_condition = false
      match_values       = ["AE"]
    }
  }

  custom_rules {
    name      = "AllowOversizedRequests"
    priority  = 19
    rule_type = "MatchRule"
    action    = "Allow"

    match_conditions {
      match_variables {
        variable_name = "RequestUri"
      }
      operator           = "Contains"
      negation_condition = false
      match_values       = ["/api/result"]
    }

    match_conditions {
      match_variables {
        variable_name = "RequestBody"
      }
      operator           = "GreaterThanOrEqual"
      negation_condition = false
      match_values       = ["3145728"]
    }

    match_conditions {
      match_variables {
        variable_name = "RequestHeaders"
        selector      = "host"
      }
      operator           = "Contains"
      negation_condition = false
      match_values       = ["pact-broker.nprd.alefed.com"]
      transforms         = ["Lowercase"]
    }

    match_conditions {
      match_variables {
        variable_name = "RequestBody"
      }
      operator           = "GreaterThanOrEqual"
      negation_condition = false
      match_values       = ["2095104"]
    }

    match_conditions {
      match_variables {
        variable_name = "RequestUri"
      }
      operator           = "BeginsWith"
      negation_condition = false
      match_values       = ["/graphql"]
    }

    match_conditions {
      match_variables {
        variable_name = "RequestBody"
      }
      operator           = "GreaterThanOrEqual"
      negation_condition = false
      match_values       = ["204800"]
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}


# WAF Policy is managed by Terraform
# Listener associations are managed manually in Azure Portal
# To associate WAF with a listener:
# 1. Go to Azure Portal → Application Gateway → Listeners
# 2. Select the listener → Edit
# 3. Choose WAF Policy: ibdaa-nprod-agw-waf
