# Load Balancer Alerts
# These alerts monitor the health and performance of the load balancer

locals {
  # Determine which load balancer to monitor based on lb_alert_target
  lb_id = var.lb_alert_target == "external" ? azurerm_lb.external.id : azurerm_lb.internal.id
  lb_name = var.lb_alert_target == "external" ? azurerm_lb.external.name : azurerm_lb.internal.name
}

# Health Probe Failed Alert
resource "azurerm_monitor_metric_alert" "lb_health_probe_failed" {
  count = var.enable_lb_alerts ? 1 : 0

  name                = "${local.lb_name}-health-probe-failed"
  resource_group_name = var.resource_group_name
  scopes              = [local.lb_id]
  description         = "Backend unavailable (Health Probe < ${var.lb_health_probe_failed_threshold}%)"
  severity            = 0
  frequency           = "PT5M"
  window_size         = "PT5M"
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "DipAvailability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = var.lb_health_probe_failed_threshold
  }

  action {
    action_group_id = var.lb_alert_action_group_id
  }
}

# Data Path Availability Alert
resource "azurerm_monitor_metric_alert" "lb_data_path_availability" {
  count = var.enable_lb_alerts ? 1 : 0

  name                = "${local.lb_name}-datapath-availability"
  resource_group_name = var.resource_group_name
  scopes              = [local.lb_id]
  description         = "Load balancer down (Data Path < ${var.lb_data_path_availability_threshold}%)"
  severity            = 0
  frequency           = "PT5M"
  window_size         = "PT5M"
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "VipAvailability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = var.lb_data_path_availability_threshold
  }

  action {
    action_group_id = var.lb_alert_action_group_id
  }
}

# SNAT Port Exhaustion Alert
resource "azurerm_monitor_metric_alert" "lb_snat_port_exhaustion" {
  count = var.enable_lb_alerts ? 1 : 0

  name                = "${local.lb_name}-snat-port-exhaustion"
  resource_group_name = var.resource_group_name
  scopes              = [local.lb_id]
  description         = "Connection limit reached (SNAT Ports > ${var.lb_snat_port_exhaustion_threshold}% used)"
  severity            = 0
  frequency           = "PT5M"
  window_size         = "PT5M"
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "UsedSnatPorts"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = var.lb_snat_port_exhaustion_threshold
  }

  action {
    action_group_id = var.lb_alert_action_group_id
  }
}

# SNAT Ports High Alert
resource "azurerm_monitor_metric_alert" "lb_snat_ports_high" {
  count = var.enable_lb_alerts ? 1 : 0

  name                = "${local.lb_name}-snat-ports-high"
  resource_group_name = var.resource_group_name
  scopes              = [local.lb_id]
  description         = "Port usage high (SNAT Ports > ${var.lb_snat_ports_high_threshold}% used)"
  severity            = 2
  frequency           = "PT15M" # Closest supported to 10m
  window_size         = "PT15M" # Closest supported to 10m
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "UsedSnatPorts"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = var.lb_snat_ports_high_threshold
  }

  action {
    action_group_id = var.lb_alert_action_group_id
  }
}

