resource "azurerm_monitor_action_group" "slack_ag" {
  name                = var.name
  resource_group_name = var.resource_group_name
  short_name          = var.short_name

  dynamic "webhook_receiver" {
    for_each = var.webhook_receivers
    content {
      name        = webhook_receiver.value.name
      service_uri = webhook_receiver.value.service_uri

      # Only set when provided; many providers accept null as "omit"
      use_common_alert_schema = try(webhook_receiver.value.use_common_alert_schema, null)
    }
  }
  tags = var.tags
}
