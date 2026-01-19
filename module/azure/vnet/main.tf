

# DDoS Protection Plan (if enabled and no existing plan ID provided and not using global plan)
resource "azurerm_network_ddos_protection_plan" "this" {
  count               = var.enable_ddos_protection && var.ddos_protection_plan_id == null && !var.use_global_ddos_plan ? 1 : 0
  name                = var.ddos_protection_plan_name != null ? var.ddos_protection_plan_name : "${var.name}-ddos-plan"
  location            = var.ddos_protection_plan_location != null ? var.ddos_protection_plan_location : var.location
  resource_group_name = var.resource_group_name
  tags                = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

resource "azurerm_virtual_network" "this" {
  name                = var.name
  address_space       = var.address_space
  location            = var.location
  resource_group_name = var.resource_group_name
  
  # DDoS Protection Plan - Only create when enabled
  dynamic "ddos_protection_plan" {
    for_each = var.enable_ddos_protection ? [1] : []
    content {
      id     = var.use_global_ddos_plan ? var.global_ddos_plan_id : (
        var.ddos_protection_plan_id != null ? var.ddos_protection_plan_id : azurerm_network_ddos_protection_plan.this[0].id
      )
      enable = var.enable_ddos_protection
    }
  }
  
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Diagnostic Setting for VNet
resource "azurerm_monitor_diagnostic_setting" "vnet_diagnostics" {
  name                       = "${var.name}-diag"
  target_resource_id         = azurerm_virtual_network.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  metric {
    category = "AllMetrics"

    retention_policy {
      enabled = false
    }
  }
}
