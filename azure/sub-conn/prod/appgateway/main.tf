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
}

# Data source to reference existing appgateway subnet
# This Application Gateway serves as backend services for Fortinet Firewall
# Traffic Flow: Internet → Fortinet Firewall → Application Gateway → Internal Subnet
data "azurerm_subnet" "appgateway_subnet" {
  name                 = "sub-app-gw"
  virtual_network_name = "vnet-prod"
  resource_group_name  = "rg-prod"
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

# Get current Azure client configuration
data "azurerm_client_config" "current" {}

# Data source for User Assigned Identity used by App Gateway to access Key Vault
data "azurerm_user_assigned_identity" "agw_kv_cert" {
  name                = "agw-kv-cert"
  resource_group_name = "rg-nprod"
}

# Data sources for SSL Certificates in Key Vault
data "azurerm_key_vault_secret" "star_alefed_com" {
  name         = "star-alefed-com"
  key_vault_id = data.azurerm_key_vault.global_keyvault.id
}

data "azurerm_key_vault_secret" "pfx_abjadiyanprd" {
  name         = "pfx-abjadiyanprd"
  key_vault_id = data.azurerm_key_vault.global_keyvault.id
}

data "azurerm_key_vault_secret" "wildcard_gcc_alefed_com" {
  name         = "star-gcc-alefed-com"
  key_vault_id = data.azurerm_key_vault.global_keyvault.id
}

# Regional WAF Policy using dedicated module
module "appgw_waf_policy" {
  source = "../../../../module/azure/waf-policy"

  policy_name         = "prod-appgw-waf-policy"
  resource_group_name = "rg-prod"
  location            = "UAE North"

  # Base policy settings
  policy_enabled       = true
  policy_mode          = "Prevention"
  request_body_check   = true
  file_upload_limit_mb = 100

  managed_rule_set_type    = "Microsoft_DefaultRuleSet"
  managed_rule_set_version = "2.1"

  tags = local.tags
}


# Application Gateway Module
module "prod_application_gateway" {
  source = "../../../../module/azure/appgateway"

  name_prefix         = "prod"
  location            = "UAE North"
  resource_group_name = "rg-prod"
  subnet_id           = data.azurerm_subnet.appgateway_subnet.id
  private_ip_address  = "10.200.10.5"

  # SKU
  sku_name = "WAF_v2"
  sku_tier = "WAF_v2"

  # Autoscale
  autoscale_configuration = {
    min_capacity = 1
    max_capacity = 10
  }

  # Zones
  availability_zones_enabled = true
  availability_zones         = ["2", "1"]

  # SSL Certificates
  ssl_certificate_name = "star-alefed-com"
  key_vault_secret_id  = data.azurerm_key_vault_secret.star_alefed_com.versionless_id

  extra_ssl_certificates = [
    {
      name                = "pfx-abjadiyanprd"
      key_vault_secret_id = data.azurerm_key_vault_secret.pfx_abjadiyanprd.versionless_id
    },
    {
      name                = "wildcard-gcc-alefed-com"
      key_vault_secret_id = data.azurerm_key_vault_secret.wildcard_gcc_alefed_com.versionless_id
    }
  ]

  # Frontend Configuration
  extra_frontend_ports = [
    {
      name = "port_801"
      port = 801
    },
    {
      name = "port_802"
      port = 802
    }
  ]

  # Global settings
  global_request_buffering_enabled  = true
  global_response_buffering_enabled = false

  # Diagnostics
  enable_diagnostic_settings = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.law_global.id

  # WAF Policy
  waf_policy_id = module.appgw_waf_policy.waf_policy_id

  # Identity
  user_assigned_identity_ids = [
    data.azurerm_user_assigned_identity.agw_kv_cert.id
  ]

  # Probes
  health_probe_enabled             = false
  default_http_settings_probe_name = null

  extra_probes = [
    {
      name                = "IBDAA-perf-http-healthsetting"
      protocol            = "Http"
      host                = "10.209.5.20"
      path                = "/healthz"
      interval            = 30
      timeout             = 30
      unhealthy_threshold = 3
      status_code_ranges  = ["200-399"]
    },
    {
      name                = "IBDAA-prod-http-healthsetting"
      protocol            = "Http"
      host                = "10.209.1.22"
      path                = "/"
      interval            = 30
      timeout             = 30
      unhealthy_threshold = 3
      status_code_ranges  = ["200-399"]
    },
    {
      name                = "gcc-http-healthsetting"
      protocol            = "Http"
      host                = "10.202.1.192"
      path                = "/healthz"
      interval            = 30
      timeout             = 30
      unhealthy_threshold = 3
      status_code_ranges  = ["200-399"]
    }
  ]

  # Backend Pools
  backend_ip_addresses = ["10.200.20.10"] # for "backend-pool"

  extra_backend_pools = [
    {
      name         = "gcc-prod-pool"
      ip_addresses = ["10.202.1.192"]
      fqdns        = []
    },
    {
      name         = "ibda-perf-pool"
      ip_addresses = ["10.209.5.20"]
      fqdns        = []
    },
    {
      name         = "ibda-prod-pool"
      ip_addresses = ["10.209.1.22"]
      fqdns        = []
    }
  ]

  # HTTP Settings
  disable_default_http_settings = true
  backend_port                  = 80 # default for http-settings (unused when disabled)
  backend_protocol              = "Http"
  request_timeout               = 60

  extra_http_settings = [
    {
      name                                 = "gcc-http-settings"
      port                                 = 80
      protocol                             = "Http"
      request_timeout                      = 60
      probe_name                           = "gcc-http-healthsetting"
      affinity_cookie_name                 = null
      cookie_based_affinity                = "Disabled"
      pick_host_name_from_backend_address  = false
      dedicated_backend_connection_enabled = false
      trusted_root_certificate_names       = []
    },
    {
      name                                 = "http-settings"
      port                                 = 80
      protocol                             = "Http"
      request_timeout                      = 60
      probe_name                           = null
      affinity_cookie_name                 = "ApplicationGatewayAffinity"
      cookie_based_affinity                = "Disabled"
      pick_host_name_from_backend_address  = false
      dedicated_backend_connection_enabled = false
      trusted_root_certificate_names       = []
    },
    {
      name                                 = "ibda-perf-http"
      port                                 = 80
      protocol                             = "Http"
      request_timeout                      = 20
      probe_name                           = "IBDAA-perf-http-healthsetting"
      affinity_cookie_name                 = "ApplicationGatewayAffinity"
      cookie_based_affinity                = "Disabled"
      pick_host_name_from_backend_address  = false
      dedicated_backend_connection_enabled = false
      trusted_root_certificate_names       = []
    },
    {
      name                                 = "ibda-perf-https"
      port                                 = 443
      protocol                             = "Https"
      request_timeout                      = 20
      probe_name                           = null
      affinity_cookie_name                 = "ApplicationGatewayAffinity"
      cookie_based_affinity                = "Disabled"
      pick_host_name_from_backend_address  = false
      dedicated_backend_connection_enabled = false
      trusted_root_certificate_names       = []
    },
    {
      name                                 = "ibdaa-prod-http"
      port                                 = 80
      protocol                             = "Http"
      request_timeout                      = 20
      probe_name                           = "IBDAA-prod-http-healthsetting"
      affinity_cookie_name                 = "ApplicationGatewayAffinity"
      cookie_based_affinity                = "Disabled"
      pick_host_name_from_backend_address  = false
      dedicated_backend_connection_enabled = false
      trusted_root_certificate_names       = []
    },
    {
      name                                 = "ibdaa-prod-https"
      port                                 = 443
      protocol                             = "Https"
      request_timeout                      = 20
      probe_name                           = null
      affinity_cookie_name                 = "ApplicationGatewayAffinity"
      cookie_based_affinity                = "Disabled"
      pick_host_name_from_backend_address  = false
      dedicated_backend_connection_enabled = false
      trusted_root_certificate_names       = []
    }
  ]

  # Listeners
  disable_default_listeners = true
  extra_http_listeners = [
    {
      name                           = "gcc-http-public-listner"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["demo.alefed.com", "schools.alefed.com"]
    },
    {
      name                           = "gcc-https-public-listner"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-alefed-com"
      host_names                     = ["demo.alefed.com", "schools.alefed.com"]
    },
    {
      name                           = "gcc-private-http"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["*gcc.alefed.com"]
    },
    {
      name                           = "gcc-private-https"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "wildcard-gcc-alefed-com"
      host_names                     = ["*gcc.alefed.com"]
    },
    {
      name                           = "ibdaa-perf-https-private-listner"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-alefed-com"
      host_names                     = ["cron-service-perf-az.abjadiyat.com", "abjadiyat-cron-service-perf-az.abjadiyat.com", "api-perf-az.abjadiyat.com", "skooner-az-perf.abjadiyat.com"]
    },
    {
      name                           = "ibdaa-perf-https-public-listner"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "pfx-abjadiyanprd"
      host_names                     = ["abjadiyat-web-api-perf.abjadiyat.com", "*.abjadiyat.com"]
    },
    {
      name                           = "ibdaa-prod-https-public-listner"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-alefed-com"
      host_names                     = ["abjadiyat-web-api.abjadiyat.com"]
    },
    {
      name                           = "ibdpaa-perf-http-private-listner"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "port_801"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["cron-service-perf-az.abjadiyat.com", "abjadiyat-cron-service-perf-az.abjadiyat.com", "skooner-az-perf.abjadiyat.com"]
    },
    {
      name                           = "ibdpaa-perf-http-public-listner"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["abjadiyat-web-api-perf.abjadiyat.com"]
    },
    {
      name                           = "ibdpaa-prod-http-private-listner"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "port_802"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["abjadiyat-cron-service-az.abjadiyat.com", "skooner-az.abjadiyat.com", "cron-service-az.abjadiyat.com"]
    },
    {
      name                           = "ibdpaa-prod-http-public-listner"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
      require_sni                    = false
      ssl_certificate_name           = null
      host_names                     = ["abjadiyat-web-api.abjadiyat.com"]
    },
    {
      name                           = "ibdpaa-prod-https-private-listner"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      require_sni                    = true
      ssl_certificate_name           = "star-alefed-com"
      host_names                     = ["abjadiyat-cron-service-az.abjadiyat.com", "skooner-az.abjadiyat.com", "cron-service-az.abjadiyat.com"]
    }
  ]

  # Redirects
  enable_http_to_https_redirect = false
  extra_redirect_configurations = [
    {
      name                 = "gcc-http-public"
      redirect_type        = "Permanent"
      target_listener_name = "gcc-https-public-listner"
      include_path         = true
      include_query_string = true
    },
    {
      name                 = "gcc-internal-http-private"
      redirect_type        = "Permanent"
      target_listener_name = "gcc-private-https"
      include_path         = true
      include_query_string = true
    }
  ]

  # Routing Rules
  disable_default_routing_rules = true
  extra_request_routing_rules = [
    {
      name                        = "gcc-http-public"
      rule_type                   = "Basic"
      http_listener_name          = "gcc-http-public-listner"
      redirect_configuration_name = "gcc-http-public"
      priority                    = 185
    },
    {
      name                        = "gcc-internal-http-private"
      rule_type                   = "Basic"
      http_listener_name          = "gcc-private-http"
      redirect_configuration_name = "gcc-internal-http-private"
      priority                    = 190
    },
    {
      name                       = "gcc-https-public"
      rule_type                  = "Basic"
      http_listener_name         = "gcc-https-public-listner"
      backend_address_pool_name  = "gcc-prod-pool"
      backend_http_settings_name = "gcc-http-settings"
      priority                   = 180
    },
    {
      name                       = "gcc-internal-https-private"
      rule_type                  = "Basic"
      http_listener_name         = "gcc-private-https"
      backend_address_pool_name  = "gcc-prod-pool"
      backend_http_settings_name = "gcc-http-settings"
      priority                   = 195
    },
    {
      name                       = "ibda-perf-http-public"
      rule_type                  = "Basic"
      http_listener_name         = "ibdaa-perf-https-public-listner"
      backend_address_pool_name  = "ibda-perf-pool"
      backend_http_settings_name = "ibda-perf-http"
      priority                   = 145
    },
    {
      name                       = "ibda-perf-http-private"
      rule_type                  = "Basic"
      http_listener_name         = "ibdpaa-perf-http-private-listner"
      backend_address_pool_name  = "ibda-perf-pool"
      backend_http_settings_name = "ibda-perf-http"
      priority                   = 120
    },
    {
      name                       = "ibda-perf-https-public"
      rule_type                  = "Basic"
      http_listener_name         = "ibdpaa-perf-http-public-listner"
      backend_address_pool_name  = "ibda-perf-pool"
      backend_http_settings_name = "ibda-perf-http"
      priority                   = 130
    },
    {
      name                       = "ibda-perf-https-private"
      rule_type                  = "Basic"
      http_listener_name         = "ibdaa-perf-https-private-listner"
      backend_address_pool_name  = "ibda-perf-pool"
      backend_http_settings_name = "ibda-perf-https"
      priority                   = 105
    },
    {
      name                       = "ibda-prod-http-private"
      rule_type                  = "Basic"
      http_listener_name         = "ibdpaa-prod-http-private-listner"
      backend_address_pool_name  = "ibda-prod-pool"
      backend_http_settings_name = "ibdaa-prod-http"
      priority                   = 125
    },
    {
      name                       = "ibda-prod-http-public"
      rule_type                  = "Basic"
      http_listener_name         = "ibdpaa-prod-http-public-listner"
      backend_address_pool_name  = "ibda-prod-pool"
      backend_http_settings_name = "ibdaa-prod-http"
      priority                   = 135
    },
    {
      name                       = "ibda-prod-https-private"
      rule_type                  = "Basic"
      http_listener_name         = "ibdaa-prod-https-public-listner"
      backend_address_pool_name  = "ibda-prod-pool"
      backend_http_settings_name = "ibdaa-prod-https"
      priority                   = 110
    },
    {
      name                       = "ibda-prod-https-public"
      rule_type                  = "Basic"
      http_listener_name         = "ibdpaa-prod-https-private-listner"
      backend_address_pool_name  = "ibda-prod-pool"
      backend_http_settings_name = "ibdaa-prod-https"
      priority                   = 140
    }
  ]

  tags = local.tags
}
