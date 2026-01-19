# VNet Monitoring Alerts
# All VNet-specific alerts are defined in this file

locals {
  metric_namespace = "Microsoft.Network/virtualNetworks"
}

# VNet DDoS Attack Alert
resource "azurerm_monitor_metric_alert" "vnet_ddos_attack" {
  count               = var.enable_alerts && try(var.alerts.ddos_attack.enabled, false) ? 1 : 0
  name                = "${azurerm_virtual_network.this.name}-ddos-attack"
  resource_group_name = var.resource_group_name
  scopes              = [azurerm_virtual_network.this.id]
  description         = "DDoS attack detected"
  severity            = try(var.alerts.ddos_attack.severity, 0)
  frequency           = try(var.alerts.ddos_attack.frequency, "PT1M")
  window_size         = try(var.alerts.ddos_attack.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "IfUnderDDoSAttack"
    aggregation      = "Maximum"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.ddos_attack.threshold, 0)
  }

  action {
    action_group_id = var.action_group_id
  }

  tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

  lifecycle {
    ignore_changes = [tags]
  }
}

