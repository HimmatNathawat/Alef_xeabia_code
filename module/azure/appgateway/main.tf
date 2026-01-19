# Public IP for Application Gateway
resource "azurerm_public_ip" "appgw" {
  name                = "${var.name_prefix}-appgw-public-ip"
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = var.public_ip_allocation_method
  sku                 = var.public_ip_sku
  # if disabled, pass []; otherwise use provided zones
  zones = var.availability_zones_enabled ? var.availability_zones_pip : []
  tags  = var.tags
  lifecycle {
    create_before_destroy = true
    ignore_changes        = [tags["Created"]]
  }
}

# Application Gateway
resource "azurerm_application_gateway" "main" {
  name                = "${var.name_prefix}-appgw"
  resource_group_name = var.resource_group_name
  location            = var.location
  zones               = var.availability_zones_enabled ? var.availability_zones : []
  tags                = var.tags

  # Use v2 SKUs if you want rule priority + autoscale features
  sku {
    name = var.sku_name # e.g. "Standard_v2" or "WAF_v2"
    tier = var.sku_tier # e.g. "Standard_v2" or "WAF_v2"
    # Only set capacity if autoscale is not configured
    capacity = var.autoscale_configuration == null ? var.capacity : null
  }

  # Auto-scaling configuration
  dynamic "autoscale_configuration" {
    for_each = var.autoscale_configuration != null ? [var.autoscale_configuration] : []
    content {
      min_capacity = autoscale_configuration.value.min_capacity
      max_capacity = autoscale_configuration.value.max_capacity
    }
  }

  gateway_ip_configuration {
    name      = "gateway-ip-configuration"
    subnet_id = var.subnet_id
  }

  # Frontend ports
  frontend_port {
    name = "http-port"
    port = 80
  }
  frontend_port {
    name = "https-port"
    port = 443
  }

  # Extra frontend ports
  dynamic "frontend_port" {
    for_each = var.extra_frontend_ports
    content {
      name = frontend_port.value.name
      port = frontend_port.value.port
    }
  }

  # Public frontend
  frontend_ip_configuration {
    name                 = "frontend-ip-configuration"
    public_ip_address_id = azurerm_public_ip.appgw.id
  }

  # Private frontend (if private IP is specified)
  dynamic "frontend_ip_configuration" {
    for_each = var.private_ip_address != null ? [1] : []
    content {
      name                          = "private-frontend-ip-configuration"
      private_ip_address            = var.private_ip_address
      private_ip_address_allocation = "Static"
      subnet_id                     = var.subnet_id
    }
  }

  # Backend pool WITH targets (don't create a separate pool resource)
  # Note: Order matters - this is always created first
  backend_address_pool {
    name = "backend-pool"
    # Provider 4.x supports either fqdns/ip_addresses OR backend_addresses blocks.
    # Using attributes keeps it simple with your variables.
    fqdns        = var.backend_fqdns
    ip_addresses = var.backend_ip_addresses
  }

  # Extra backend pools (created after the base backend-pool)
  dynamic "backend_address_pool" {
    for_each = var.extra_backend_pools
    content {
      name         = backend_address_pool.value.name
      fqdns        = backend_address_pool.value.fqdns
      ip_addresses = backend_address_pool.value.ip_addresses
    }
  }

  # Backend HTTP settings (attach the probe if enabled)
  dynamic "backend_http_settings" {
    for_each = var.disable_default_http_settings ? [] : [1]
    content {
      name                                = "http-settings"
      cookie_based_affinity               = var.cookie_based_affinity
      port                                = var.backend_port
      protocol                            = var.backend_protocol
      request_timeout                     = var.request_timeout
      affinity_cookie_name                = "ApplicationGatewayAffinity"
      pick_host_name_from_backend_address = false

      # If you enabled a probe below, wire it here; null is ignored by provider.
      # Allow override of probe name via variable
      probe_name = var.default_http_settings_probe_name != null ? var.default_http_settings_probe_name : (var.health_probe_enabled ? "health-probe" : null)
    }
  }

  # Extra backend HTTP settings
  dynamic "backend_http_settings" {
    for_each = var.extra_http_settings
    content {
      name                                 = backend_http_settings.value.name
      cookie_based_affinity                = backend_http_settings.value.cookie_based_affinity
      port                                 = backend_http_settings.value.port
      protocol                             = backend_http_settings.value.protocol
      request_timeout                      = backend_http_settings.value.request_timeout
      probe_name                           = backend_http_settings.value.probe_name
      affinity_cookie_name                 = backend_http_settings.value.affinity_cookie_name
      pick_host_name_from_backend_address  = backend_http_settings.value.pick_host_name_from_backend_address
      dedicated_backend_connection_enabled = backend_http_settings.value.dedicated_backend_connection_enabled
      trusted_root_certificate_names       = backend_http_settings.value.trusted_root_certificate_names
    }
  }

  # HTTP listener (only if not disabled and not provided via extra_http_listeners)
  dynamic "http_listener" {
    for_each = !var.disable_default_listeners && !contains([for l in var.extra_http_listeners : l.name], "http-listener") ? [1] : []
    content {
      name                           = "http-listener"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
    }
  }

  # Private HTTP listener (if private IP is specified and not provided via extra_http_listeners)
  dynamic "http_listener" {
    for_each = !var.disable_default_listeners && var.private_ip_address != null && !contains([for l in var.extra_http_listeners : l.name], "private-http-listener") ? [1] : []
    content {
      name                           = "private-http-listener"
      frontend_ip_configuration_name = "private-frontend-ip-configuration"
      frontend_port_name             = "http-port"
      protocol                       = "Http"
    }
  }

  # HTTPS listener (only if not disabled, SSL cert provided and not in extra_http_listeners)
  dynamic "http_listener" {
    for_each = !var.disable_default_listeners && var.ssl_certificate_name != null && !contains([for l in var.extra_http_listeners : l.name], "https-listener") ? [1] : []
    content {
      name                           = "https-listener"
      frontend_ip_configuration_name = "frontend-ip-configuration"
      frontend_port_name             = "https-port"
      protocol                       = "Https"
      ssl_certificate_name           = var.ssl_certificate_name
    }
  }

  # Extra listeners
  dynamic "http_listener" {
    for_each = var.extra_http_listeners
    content {
      name                           = http_listener.value.name
      frontend_ip_configuration_name = http_listener.value.frontend_ip_configuration_name
      frontend_port_name             = http_listener.value.frontend_port_name
      protocol                       = http_listener.value.protocol
      require_sni                    = http_listener.value.require_sni != null ? http_listener.value.require_sni : false
      ssl_certificate_name           = http_listener.value.ssl_certificate_name != null ? http_listener.value.ssl_certificate_name : null
      host_names                     = length(http_listener.value.host_names) > 0 ? http_listener.value.host_names : null
    }
  }

  # SSL certificate from Key Vault only (no inline certificates)
  dynamic "ssl_certificate" {
    for_each = var.ssl_certificate_name != null && var.key_vault_secret_id != null ? [1] : []
    content {
      name                = var.ssl_certificate_name
      key_vault_secret_id = var.key_vault_secret_id
    }
  }

  # Extra SSL certificates from Key Vault
  dynamic "ssl_certificate" {
    for_each = var.extra_ssl_certificates
    content {
      name                = ssl_certificate.value.name
      key_vault_secret_id = ssl_certificate.value.key_vault_secret_id
    }
  }

  # Health probe (only if enabled AND not already provided via extra_probes AND we're using it for default http-settings)
  dynamic "probe" {
    for_each = var.health_probe_enabled && !contains([for p in var.extra_probes : p.name], "health-probe") && (var.default_http_settings_probe_name == null || var.default_http_settings_probe_name == "health-probe") ? [1] : []
    content {
      name                = "health-probe"
      protocol            = var.health_probe_protocol
      host                = var.health_probe_host
      path                = var.health_probe_path
      interval            = var.health_probe_interval
      timeout             = var.health_probe_timeout
      unhealthy_threshold = var.health_probe_unhealthy_threshold
    }
  }

  # Extra probes
dynamic "probe" {
  for_each = var.extra_probes
  content {
    name                = probe.value.name
    protocol            = probe.value.protocol
    host                = probe.value.host
    path                = probe.value.path
    interval            = probe.value.interval
    timeout             = probe.value.timeout
    unhealthy_threshold = probe.value.unhealthy_threshold

    dynamic "match" {
      for_each = length(probe.value.status_code_ranges) > 0 ? [1] : []
      content {
        status_code = probe.value.status_code_ranges
      }
    }
  }
}


  # Redirect Configurations - HTTP to HTTPS only (no HTTPS to HTTP redirection)
  dynamic "redirect_configuration" {
    for_each = (var.ssl_certificate_name != null && var.enable_http_to_https_redirect) ? [1] : []
    content {
      name                 = var.redirect_configuration_name != null ? var.redirect_configuration_name : "http-to-https-redirect"
      redirect_type        = var.redirect_type_http_to_https
      target_listener_name = var.redirect_target_listener_name != null ? var.redirect_target_listener_name : "https-listener"
      include_path         = true
      include_query_string = true
    }
  }

  # Extra Redirect Configurations
  dynamic "redirect_configuration" {
    for_each = var.extra_redirect_configurations
    content {
      name                 = redirect_configuration.value.name
      redirect_type        = redirect_configuration.value.redirect_type
      target_listener_name = redirect_configuration.value.target_listener_name
      include_path         = redirect_configuration.value.include_path
      include_query_string = redirect_configuration.value.include_query_string
    }
  }

  # Routing Rules with Conditional Redirection Support (only if not disabled and not provided via extra_request_routing_rules)
  dynamic "request_routing_rule" {
    for_each = !var.disable_default_routing_rules && !contains([for r in var.extra_request_routing_rules : r.name], "http-routing-rule") ? [1] : []
    content {
      name                        = "http-routing-rule"
      rule_type                   = "Basic"
      http_listener_name          = "http-listener"
      redirect_configuration_name = (var.ssl_certificate_name != null && var.enable_http_to_https_redirect) ? (var.redirect_configuration_name != null ? var.redirect_configuration_name : "http-to-https-redirect") : null
      backend_address_pool_name   = (var.ssl_certificate_name == null || !var.enable_http_to_https_redirect) ? "backend-pool" : null
      backend_http_settings_name  = (var.ssl_certificate_name == null || !var.enable_http_to_https_redirect) ? "http-settings" : null
      priority                    = 100
    }
  }

  # HTTPS Routing Rule - Direct to backend (no redirection) (only if not disabled and not provided via extra_request_routing_rules)
  dynamic "request_routing_rule" {
    for_each = !var.disable_default_routing_rules && var.ssl_certificate_name != null && !contains([for r in var.extra_request_routing_rules : r.name], "https-routing-rule") ? [1] : []
    content {
      name                       = "https-routing-rule"
      rule_type                  = "Basic"
      http_listener_name         = "https-listener"
      backend_address_pool_name  = "backend-pool"
      backend_http_settings_name = "http-settings"
      priority                   = 200
    }
  }

  # Private HTTP Routing Rule (if private IP is specified)
  # Private HTTP routing rule - only create if not provided via extra_request_routing_rules
  dynamic "request_routing_rule" {
    for_each = !var.disable_default_routing_rules && var.private_ip_address != null && !contains([for r in var.extra_request_routing_rules : r.http_listener_name], "private-http-listener") ? [1] : []
    content {
      name                       = "private-http-routing-rule"
      rule_type                  = "Basic"
      http_listener_name         = "private-http-listener"
      backend_address_pool_name  = "backend-pool"
      backend_http_settings_name = "http-settings"
      priority                   = 300
    }
  }

  # Extra routing rules
  dynamic "request_routing_rule" {
    for_each = var.extra_request_routing_rules
    content {
      name                        = request_routing_rule.value.name
      rule_type                   = request_routing_rule.value.rule_type
      http_listener_name          = request_routing_rule.value.http_listener_name
      backend_address_pool_name   = try(request_routing_rule.value.backend_address_pool_name, null)
      backend_http_settings_name  = try(request_routing_rule.value.backend_http_settings_name, null)
      priority                    = request_routing_rule.value.priority
      redirect_configuration_name = try(request_routing_rule.value.redirect_configuration_name, null)
    }
  }

  # UserAssigned Managed Identity (if needed for Key Vault access)
  dynamic "identity" {
    for_each = var.user_assigned_identity_ids != null ? [1] : []
    content {
      type         = "UserAssigned"
      identity_ids = var.user_assigned_identity_ids
    }
  }

  # WAF Configuration - Support both inline and external WAF
  # Inline WAF (disabled by default, use external policy instead)
  dynamic "waf_configuration" {
    for_each = (var.waf_enabled && var.waf_managed_rules_enabled && var.waf_policy_id == null) ? [1] : []
    content {
      enabled                  = true
      firewall_mode            = var.waf_firewall_mode
      rule_set_type            = "OWASP"
      rule_set_version         = var.waf_rule_set_version
      file_upload_limit_mb     = var.waf_file_upload_limit_mb
      max_request_body_size_kb = var.waf_max_request_body_size_kb
    }
  }

  # Firewall Policy ID - For WAF_v2 SKU, this attaches the external WAF policy
  # This is the correct attribute name for Azure Provider
  firewall_policy_id = var.waf_policy_id

  # Global settings block (for request/response buffering)
  dynamic "global" {
    for_each = var.global_request_buffering_enabled != null || var.global_response_buffering_enabled != null ? [1] : []
    content {
      request_buffering_enabled  = var.global_request_buffering_enabled
      response_buffering_enabled = var.global_response_buffering_enabled
    }
  }

  depends_on = [azurerm_public_ip.appgw]
  lifecycle {
    create_before_destroy = true
    ignore_changes        = [tags]
  }
}

# Application Insights for Application Gateway
resource "azurerm_application_insights" "appgw_insights" {
  count               = var.enable_application_insights ? 1 : 0
  name                = "${var.name_prefix}-appgw-insights"
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = var.log_analytics_workspace_id
  application_type    = "web"
  retention_in_days   = var.app_insights_retention_days

  tags = var.tags
  lifecycle {
    ignore_changes = [tags]
  }
}

# Diagnostic Settings for Application Gateway
resource "azurerm_monitor_diagnostic_setting" "appgw_diagnostics" {
  count                      = var.enable_diagnostic_settings && var.log_analytics_workspace_id != null ? 1 : 0
  name                       = "${var.name_prefix}-appgw-diagnostics"
  target_resource_id         = azurerm_application_gateway.main.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  dynamic "enabled_log" {
    for_each = var.diagnostic_log_categories
    content {
      category_group = enabled_log.value
    }
  }

  dynamic "enabled_metric" {
    for_each = var.diagnostic_metric_categories
    content {
      category = enabled_metric.value
    }
  }

  lifecycle {
    create_before_destroy = true
    # Note: retention_policy is deprecated for Log Analytics destinations
    # Retention is managed at the Log Analytics workspace level
    # If retention_policy appears in plan, it's safe to ignore as it doesn't apply
  }
}

