# Service Plan - external reference only

# Application Insights - create only if enabled
resource "azurerm_application_insights" "app_insights" {
  count               = var.application_insights_enabled ? 1 : 0
  name                = var.application_insights_name
  location            = var.location
  resource_group_name = var.resource_group_name
  workspace_id        = var.log_analytics_workspace_id
  application_type    = "web"

   tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
  lifecycle {
    ignore_changes = [tags["Created"]]
  }
}

# 2) Linux Function App
resource "azurerm_linux_function_app" "function" {
  name                = var.function_app_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = var.service_plan_id
  https_only          = var.https_only

  # Disable public access
  public_network_access_enabled = false

  # Storage details
  storage_account_name       = var.storage_account_name

  # Use managed identity for storage access
  storage_uses_managed_identity = var.storage_uses_managed_identity



  identity {
    type = var.identity_type
  }

  site_config {
    vnet_route_all_enabled = var.vnet_route_all_enabled

    dynamic "application_stack" {
      for_each = var.functions_worker_runtime == "python" && var.python_version != null ? [1] : []
      content {
        python_version = var.python_version
      }
    }

    dynamic "application_stack" {
      for_each = var.functions_worker_runtime == "node" && var.node_version != null ? [1] : []
      content {
        node_version = var.node_version
      }
    }

    dynamic "application_stack" {
      for_each = var.functions_worker_runtime == "dotnet" && var.dotnet_version != null ? [1] : []
      content {
        dotnet_version = var.dotnet_version
      }
    }

    dynamic "application_stack" {
      for_each = var.functions_worker_runtime == "java" && var.java_version != null ? [1] : []
      content {
        java_version = var.java_version
      }
    }

    dynamic "application_stack" {
      for_each = var.functions_worker_runtime == "powershell" && var.powershell_core_version != null ? [1] : []
      content {
        powershell_core_version = var.powershell_core_version
      }
    }
  }

  app_settings = merge(
    {
      # Core Function App Settings - only add if not already present
      FUNCTIONS_WORKER_RUNTIME         = var.functions_worker_runtime
    },
    var.app_settings
  )

   tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
   lifecycle {
    ignore_changes = [
      # Ignore all app_settings changes to preserve existing configuration
      app_settings,
      # Ignore storage and network changes
      storage_account_access_key,
      virtual_network_subnet_id,
      # Ignore site_config changes to preserve existing IP restrictions
      site_config,
      # Ignore public network access changes
      public_network_access_enabled, tags["Created"], sticky_settings,
      # Ignore system-managed App Insights tag
      tags["hidden-link: /app-insights-resource-id"]
    ]
  }
}


# 3) VNet Integration (Swift)
#    Created only if subnet id is provided
resource "azurerm_app_service_virtual_network_swift_connection" "function_vnet_integration" {
  count          = var.vnet_outbound_subnet_id == null ? 0 : 1
  app_service_id = azurerm_linux_function_app.function.id
  subnet_id      = var.vnet_outbound_subnet_id
}

# Blob Data Contributor
resource "azurerm_role_assignment" "func_blob_contrib" {
  scope                = var.storage_account_id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_linux_function_app.function.identity[0].principal_id

  depends_on = [azurerm_linux_function_app.function]
}

# File Data SMB Share Contributor
resource "azurerm_role_assignment" "func_file_contrib" {
  scope                = var.storage_account_id
  role_definition_name = "Storage File Data SMB Share Contributor"
  principal_id         = azurerm_linux_function_app.function.identity[0].principal_id

  depends_on = [azurerm_linux_function_app.function]
}

# Table Data Contributor
resource "azurerm_role_assignment" "func_table_contrib" {
  scope                = var.storage_account_id
  role_definition_name = "Storage Table Data Contributor"
  principal_id         = azurerm_linux_function_app.function.identity[0].principal_id

  depends_on = [azurerm_linux_function_app.function]
}

# Queue Data Contributor
resource "azurerm_role_assignment" "func_queue_contrib" {
  scope                = var.storage_account_id
  role_definition_name = "Storage Queue Data Contributor"
  principal_id         = azurerm_linux_function_app.function.identity[0].principal_id

  depends_on = [azurerm_linux_function_app.function]
}

resource "azurerm_role_assignment" "func_storage_account_contrib" {
  scope                = var.storage_account_id
  role_definition_name = "Storage Account Contributor"
  principal_id         = azurerm_linux_function_app.function.identity[0].principal_id

  depends_on = [azurerm_linux_function_app.function]
}

# Diagnostic Settings for Function App
resource "azurerm_monitor_diagnostic_setting" "function_app_diagnostics" {
  count = var.enable_diagnostic_settings && var.storage_account_id_sa != null ? 1 : 0

  name                       = "${var.function_app_name}-diagnostics"
  target_resource_id         = azurerm_linux_function_app.function.id
  storage_account_id = var.storage_account_id_sa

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
