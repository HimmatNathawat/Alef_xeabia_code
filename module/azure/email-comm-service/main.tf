data "azurerm_resource_group" "acs" {
  count = var.create_resource_group ? 0 : 1
  name  = var.resource_group_name
}

# Optionally create the resource group if requested
resource "azurerm_resource_group" "acs" {
  count    = var.create_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Local to resolve the resource group name
locals {
  rg_name = var.create_resource_group ? azurerm_resource_group.acs[0].name : data.azurerm_resource_group.acs[0].name
  rg_location = var.create_resource_group ? azurerm_resource_group.acs[0].location : data.azurerm_resource_group.acs[0].location
}

# Azure Communication Service
resource "azurerm_communication_service" "main" {
  name                = var.communication_service_name
  resource_group_name = local.rg_name
  data_location       = var.data_location
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Email Service (optional)
resource "azurerm_email_communication_service" "main" {
  count               = var.create_email_service ? 1 : 0
  name                = var.email_service_name
  resource_group_name = local.rg_name
  data_location       = var.data_location
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Email Domain (optional)
resource "azurerm_email_communication_service_domain" "main" {
  count                            = var.create_email_service && var.email_domain_name != null ? 1 : 0
  name                             = var.email_domain_name
  email_service_id                 = azurerm_email_communication_service.main[0].id
  domain_management                = var.email_domain_management
  user_engagement_tracking_enabled = var.user_engagement_tracking_enabled
  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Link Email to Communication Service (optional)
resource "azurerm_communication_service_email_domain_association" "main" {
  count                    = var.create_email_service && var.email_domain_name != null ? 1 : 0
  communication_service_id = azurerm_communication_service.main.id
  email_service_domain_id  = azurerm_email_communication_service_domain.main[0].id
}

resource "azurerm_email_communication_service_domain_sender_username" "senders" {
  for_each = (
    var.create_email_service &&
    var.email_domain_name != null
  ) ? var.sender_usernames : {}

  name                    = each.key
  email_service_domain_id = azurerm_email_communication_service_domain.main[0].id
  display_name            = each.value.display_name
}

resource "azurerm_monitor_diagnostic_setting" "communication_service" {
  count = (
    var.enable_diagnostics &&
    (
      var.diagnostic_storage_account_id != null ||
      var.diagnostic_log_analytics_workspace_id != null
    )
  ) ? 1 : 0

  name               = "diag-communication-service"
  target_resource_id = azurerm_communication_service.main.id

  storage_account_id         = var.diagnostic_storage_account_id
  log_analytics_workspace_id = var.diagnostic_log_analytics_workspace_id

  enabled_log {
    category_group = "allLogs"
  }

  # Optional – metrics are allowed
  enabled_metric {
    category = "Traffic"
  }
}
