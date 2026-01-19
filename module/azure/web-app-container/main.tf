# Terraform Module: Azure Web App for Containers (with VNet Integration & Private Endpoint)

# Linux Web App (Container)
resource "azurerm_linux_web_app" "app" {
  name                = var.app_name
  resource_group_name = var.resource_group_name
  location            = var.location
  service_plan_id     = var.service_plan_id

  public_network_access_enabled = var.public_network_access_enabled
  vnet_image_pull_enabled       = var.vnet_image_pull_enabled

  # Regional VNet Integration (outbound). Accepts null when not used.
  virtual_network_subnet_id              = var.vnet_integration_subnet_id
  virtual_network_backup_restore_enabled = var.virtual_network_backup_restore_enabled

  site_config {
    health_check_eviction_time_in_min = var.health_check_eviction_time_in_min
    health_check_path                 = var.health_check_path
    ip_restriction_default_action     = var.ip_restriction_default_action

    # When using ACR with MI, docker_registry_* can be null.
    application_stack {
      docker_image_name        = var.docker_image_name
      docker_registry_url      = var.docker_registry_url
      docker_registry_username = var.docker_registry_username
      docker_registry_password = var.docker_registry_password
    }

    container_registry_use_managed_identity = var.use_managed_identity_for_acr

    # Route all traffic into the VNet when integration is enabled
    vnet_route_all_enabled = var.vnet_integration_subnet_id != null
    always_on              = true
    http2_enabled          = true

    # Optional startup command (null is OK)
    app_command_line = var.startup_command
  }

  app_settings = merge(
    {
      WEBSITES_ENABLE_APP_SERVICE_STORAGE = "false"
      WEBSITES_PORT                       = tostring(var.container_port)
    },
    var.startup_command == null ? {} : { WEBSITES_CONTAINER_START_TIME_LIMIT = "1800" },
    var.app_settings,
  )

  logs {
    detailed_error_messages = var.detailed_error_messages
    failed_request_tracing  = var.failed_request_tracing
    http_logs {
      file_system {
        retention_in_days = var.retention_in_days
        retention_in_mb   = var.retention_in_mb
      }
    }
  }

  # Use System Assigned identity
  identity {
    type = "SystemAssigned"
  }

  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Diagnostic Settings for Web App
resource "azurerm_monitor_diagnostic_setting" "web_app_diagnostics" {
  count                      = (var.enable_diagnostic_settings && (var.storage_account_id_sa != null || var.log_analytics_workspace_id != null)) ? 1 : 0
  name                       = "${var.app_name}-diagnostics"
  target_resource_id         = azurerm_linux_web_app.app.id
  storage_account_id         = var.storage_account_id_sa
  log_analytics_workspace_id = var.log_analytics_workspace_id

  # Enable log categories
  dynamic "enabled_log" {
    for_each = var.diagnostic_log_categories
    content {
      category = enabled_log.value
    }
  }

  # Enable metric categories
  dynamic "enabled_metric" {
    for_each = var.diagnostic_metric_categories
    content {
      category = enabled_metric.value
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "azurerm_role_assignment" "web_app_acr_repo_reader" {
  scope                = var.acr_id
  role_definition_name = "Container Registry Repository Reader"
  principal_id         = azurerm_linux_web_app.app.identity[0].principal_id

  depends_on = [azurerm_linux_web_app.app]
}
