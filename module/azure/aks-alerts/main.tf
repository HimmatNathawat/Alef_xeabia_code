# AKS Monitoring Alerts Module
# All AKS-specific alerts are defined in this file

locals {
  metric_namespace = "Microsoft.ContainerService/managedClusters"

  # Determine if we should create LB alerts (only depends on variables, not data sources)
  # If lb_id is provided OR lb_ids are provided, we should try to create alerts
  should_create_lb_alerts = var.lb_id != "" || length(var.lb_ids) > 0

  # Determine if we should create VMSS alerts (only depends on variables, not data sources)
  # If vmss_id is provided OR vmss_ids are provided, we should try to create alerts
  should_create_vmss_alerts = var.vmss_id != "" || length(var.vmss_ids) > 0

  # Condition to check if LB data source exists
  lb_data_source_exists = false # Data source moved to root

  # Get all Load Balancer IDs from input variables
  lb_ids = var.lb_id != "" ? [var.lb_id] : var.lb_ids

  # Get all Load Balancer names from input variables
  lb_names = var.lb_name != "" ? [var.lb_name] : var.lb_names

  # Condition to check if VMSS data source exists
  vmss_data_source_exists = false # Data source moved to root

  # Get all VMSS IDs from input variables
  vmss_ids = var.vmss_id != "" ? [var.vmss_id] : var.vmss_ids

  # Get all VMSS names from input variables
  vmss_names = var.vmss_name != "" ? [var.vmss_name] : var.vmss_names
}

# AKS API Server Down Alert
resource "azurerm_monitor_metric_alert" "aks_api_server_down" {
  count               = var.enable_alerts && try(var.alerts.api_server_down.enabled, false) ? 1 : 0
  name                = "${var.aks_cluster_name}-api-server-down"
  resource_group_name = var.resource_group_name
  scopes              = [var.aks_cluster_id]
  description         = "Control plane unavailable - API Server availability below threshold"
  severity            = try(var.alerts.api_server_down.severity, 0)
  frequency           = try(var.alerts.api_server_down.frequency, "PT5M")
  window_size         = try(var.alerts.api_server_down.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "apiserver_current_inflight_requests"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.api_server_down.threshold, 1)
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

# AKS Cluster Unhealthy Alert
resource "azurerm_monitor_metric_alert" "aks_cluster_unhealthy" {
  count               = var.enable_alerts && try(var.alerts.cluster_unhealthy.enabled, false) ? 1 : 0
  name                = "${var.aks_cluster_name}-cluster-unhealthy"
  resource_group_name = var.resource_group_name
  scopes              = [var.aks_cluster_id]
  description         = "Cluster control plane unhealthy"
  severity            = try(var.alerts.cluster_unhealthy.severity, 0)
  frequency           = try(var.alerts.cluster_unhealthy.frequency, "PT5M")
  window_size         = try(var.alerts.cluster_unhealthy.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "cluster_autoscaler_cluster_safe_to_autoscale"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.cluster_unhealthy.threshold, 1)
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

# AKS Node CPU Pressure Alert
resource "azurerm_monitor_metric_alert" "aks_node_cpu_pressure" {
  count               = var.enable_alerts && try(var.alerts.node_cpu_pressure.enabled, false) ? 1 : 0
  name                = "${var.aks_cluster_name}-node-cpu-pressure"
  resource_group_name = var.resource_group_name
  scopes              = [var.aks_cluster_id]
  description         = "Node CPU high - CPU usage >= threshold"
  severity            = try(var.alerts.node_cpu_pressure.severity, 2)
  frequency           = try(var.alerts.node_cpu_pressure.frequency, "PT5M")
  window_size         = try(var.alerts.node_cpu_pressure.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "node_cpu_usage_percentage"
    aggregation      = "Average"
    operator         = "GreaterThanOrEqual"
    threshold        = try(var.alerts.node_cpu_pressure.threshold, 80)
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

# AKS Node Memory Pressure Alert
resource "azurerm_monitor_metric_alert" "aks_node_memory_pressure" {
  count               = var.enable_alerts && try(var.alerts.node_memory_pressure.enabled, false) ? 1 : 0
  name                = "${var.aks_cluster_name}-node-memory-pressure"
  resource_group_name = var.resource_group_name
  scopes              = [var.aks_cluster_id]
  description         = "Node memory high - Memory usage >= threshold"
  severity            = try(var.alerts.node_memory_pressure.severity, 2)
  frequency           = try(var.alerts.node_memory_pressure.frequency, "PT5M")
  window_size         = try(var.alerts.node_memory_pressure.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "node_memory_working_set_percentage"
    aggregation      = "Average"
    operator         = "GreaterThanOrEqual"
    threshold        = try(var.alerts.node_memory_pressure.threshold, 85)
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

# AKS Node Disk Pressure Alert
resource "azurerm_monitor_metric_alert" "aks_node_disk_pressure" {
  count               = var.enable_alerts && try(var.alerts.node_disk_pressure.enabled, false) ? 1 : 0
  name                = "${var.aks_cluster_name}-node-disk-pressure"
  resource_group_name = var.resource_group_name
  scopes              = [var.aks_cluster_id]
  description         = "Node disk space low - Disk usage >= threshold"
  severity            = try(var.alerts.node_disk_pressure.severity, 2)
  frequency           = try(var.alerts.node_disk_pressure.frequency, "PT5M")
  window_size         = try(var.alerts.node_disk_pressure.window_size, "PT15M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "node_disk_usage_percentage"
    aggregation      = "Average"
    operator         = "GreaterThanOrEqual"
    threshold        = try(var.alerts.node_disk_pressure.threshold, 85)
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

# AKS Node Not Ready Alert
resource "azurerm_monitor_metric_alert" "aks_node_not_ready" {
  count               = var.enable_alerts && try(var.alerts.node_not_ready.enabled, false) ? 1 : 0
  name                = "${var.aks_cluster_name}-node-not-ready"
  resource_group_name = var.resource_group_name
  scopes              = [var.aks_cluster_id]
  description         = "Node(s) unavailable - NotReady for more than threshold"
  severity            = try(var.alerts.node_not_ready.severity, 1)
  frequency           = try(var.alerts.node_not_ready.frequency, "PT5M")
  window_size         = try(var.alerts.node_not_ready.window_size, "PT5M")
  enabled             = true

  criteria {
    metric_namespace = local.metric_namespace
    metric_name      = "kube_node_status_condition"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.node_not_ready.threshold, 0)

    dimension {
      name     = "condition"
      operator = "Include"
      values   = ["NotReady"]
    }

    dimension {
      name     = "status"
      operator = "Include"
      values   = ["true"]
    }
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

# Load Balancer Alerts


# Load Balancer Health Probe Failed Alert - Create for each LB found
resource "azurerm_monitor_metric_alert" "lb_health_probe_failed" {
  for_each = var.enable_alerts && try(var.alerts.lb_health_probe_failed.enabled, false) && local.should_create_lb_alerts ? (
    var.lb_id != "" ? { (var.lb_name != "" ? var.lb_name : "lb-0") = var.lb_id } : (
      length(local.lb_ids) > 0 ? {
        for idx, lb_id in local.lb_ids : local.lb_names[idx] => lb_id
      } : {}
    )
  ) : {}

  # Prefix with cluster name to avoid name conflicts across clusters sharing the same LB name
  name                = "${var.aks_cluster_name}-${each.key}-health-probe-failed"
  resource_group_name = var.resource_group_name
  scopes              = [each.value]
  description         = "Backend unavailable (Health Probe < ${try(var.alerts.lb_health_probe_failed.threshold, 50)}%) - ${each.key}"
  severity            = try(var.alerts.lb_health_probe_failed.severity, 0)
  frequency           = try(var.alerts.lb_health_probe_failed.frequency, "PT5M")
  window_size         = try(var.alerts.lb_health_probe_failed.window_size, "PT5M")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "DipAvailability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.lb_health_probe_failed.threshold, 50)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# Load Balancer Data Path Availability Alert - Create for each LB found
resource "azurerm_monitor_metric_alert" "lb_data_path_availability" {
  for_each = var.enable_alerts && try(var.alerts.lb_data_path_availability.enabled, false) && local.should_create_lb_alerts ? (
    var.lb_id != "" ? { (var.lb_name != "" ? var.lb_name : "lb-0") = var.lb_id } : (
      length(local.lb_ids) > 0 ? {
        for idx, lb_id in local.lb_ids : local.lb_names[idx] => lb_id
      } : {}
    )
  ) : {}

  # Prefix with cluster name to avoid name conflicts across clusters sharing the same LB name
  name                = "${var.aks_cluster_name}-${each.key}-datapath-availability"
  resource_group_name = var.resource_group_name
  scopes              = [each.value]
  description         = "Load balancer down (Data Path < ${try(var.alerts.lb_data_path_availability.threshold, 99)}%) - ${each.key}"
  severity            = try(var.alerts.lb_data_path_availability.severity, 0)
  frequency           = try(var.alerts.lb_data_path_availability.frequency, "PT5M")
  window_size         = try(var.alerts.lb_data_path_availability.window_size, "PT5M")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "VipAvailability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.lb_data_path_availability.threshold, 99)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# Load Balancer SNAT Port Exhaustion Alert - Create for each LB found
resource "azurerm_monitor_metric_alert" "lb_snat_port_exhaustion" {
  for_each = var.enable_alerts && try(var.alerts.lb_snat_port_exhaustion.enabled, false) && local.should_create_lb_alerts ? (
    var.lb_id != "" ? { (var.lb_name != "" ? var.lb_name : "lb-0") = var.lb_id } : (
      length(local.lb_ids) > 0 ? {
        for idx, lb_id in local.lb_ids : local.lb_names[idx] => lb_id
      } : {}
    )
  ) : {}

  # Prefix with cluster name to avoid name conflicts across clusters sharing the same LB name
  name                = "${var.aks_cluster_name}-${each.key}-snat-port-exhaustion"
  resource_group_name = var.resource_group_name
  scopes              = [each.value]
  description         = "Connection limit reached (SNAT Ports > ${try(var.alerts.lb_snat_port_exhaustion.threshold, 90)}% used) - ${each.key}"
  severity            = try(var.alerts.lb_snat_port_exhaustion.severity, 0)
  frequency           = try(var.alerts.lb_snat_port_exhaustion.frequency, "PT5M")
  window_size         = try(var.alerts.lb_snat_port_exhaustion.window_size, "PT5M")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "UsedSnatPorts"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.lb_snat_port_exhaustion.threshold, 90)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# Load Balancer SNAT Ports High Alert - Create for each LB found
resource "azurerm_monitor_metric_alert" "lb_snat_ports_high" {
  for_each = var.enable_alerts && try(var.alerts.lb_snat_ports_high.enabled, false) && local.should_create_lb_alerts ? (
    var.lb_id != "" ? { (var.lb_name != "" ? var.lb_name : "lb-0") = var.lb_id } : (
      length(local.lb_ids) > 0 ? {
        for idx, lb_id in local.lb_ids : local.lb_names[idx] => lb_id
      } : {}
    )
  ) : {}

  # Prefix with cluster name to avoid name conflicts across clusters sharing the same LB name
  name                = "${var.aks_cluster_name}-${each.key}-snat-ports-high"
  resource_group_name = var.resource_group_name
  scopes              = [each.value]
  description         = "Port usage high (SNAT Ports > ${try(var.alerts.lb_snat_ports_high.threshold, 80)}% used) - ${each.key}"
  severity            = try(var.alerts.lb_snat_ports_high.severity, 2)
  frequency           = try(var.alerts.lb_snat_ports_high.frequency, "PT15M")
  window_size         = try(var.alerts.lb_snat_ports_high.window_size, "PT15M")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "UsedSnatPorts"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.lb_snat_ports_high.threshold, 80)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# VMSS Alerts


# VMSS CPU Critical Alert - Create for each VMSS (one per node pool)
resource "azurerm_monitor_metric_alert" "vmss_cpu_critical" {
  for_each = var.enable_alerts && try(var.alerts.vmss_cpu_critical.enabled, false) && local.should_create_vmss_alerts ? (
    var.vmss_id != "" ? { (var.vmss_name != "" ? var.vmss_name : "vmss-0") = var.vmss_id } : (
      length(local.vmss_ids) > 0 ? {
        for idx, vmss_id in local.vmss_ids : local.vmss_names[idx] => vmss_id
      } : {}
    )
  ) : {}

  name                = "${each.key}-cpu-critical"
  resource_group_name = var.resource_group_name
  scopes              = [each.value]
  description         = "Node pool CPU high - ${each.key}"
  severity            = try(var.alerts.vmss_cpu_critical.severity, 0)
  frequency           = try(var.alerts.vmss_cpu_critical.frequency, "PT5M")
  window_size         = try(var.alerts.vmss_cpu_critical.window_size, "PT15M")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachineScaleSets"
    metric_name      = "Percentage CPU"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = try(var.alerts.vmss_cpu_critical.threshold, 85)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

# VMSS Memory Critical Alert - Create for each VMSS (one per node pool)
resource "azurerm_monitor_metric_alert" "vmss_memory_critical" {
  for_each = var.enable_alerts && try(var.alerts.vmss_memory_critical.enabled, false) && local.should_create_vmss_alerts ? (
    var.vmss_id != "" ? { (var.vmss_name != "" ? var.vmss_name : "vmss-0") = var.vmss_id } : (
      length(local.vmss_ids) > 0 ? {
        for idx, vmss_id in local.vmss_ids : local.vmss_names[idx] => vmss_id
      } : {}
    )
  ) : {}

  name                = "${each.key}-memory-critical"
  resource_group_name = var.resource_group_name
  scopes              = [each.value]
  description         = "Node pool memory low - ${each.key}"
  severity            = try(var.alerts.vmss_memory_critical.severity, 0)
  frequency           = try(var.alerts.vmss_memory_critical.frequency, "PT5M")
  window_size         = try(var.alerts.vmss_memory_critical.window_size, "PT15M")
  auto_mitigate       = true
  enabled             = true
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Compute/virtualMachineScaleSets"
    metric_name      = "Available Memory Percentage"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = try(var.alerts.vmss_memory_critical.threshold, 15)
  }

  action {
    action_group_id = var.action_group_id
  }

  lifecycle {
    ignore_changes = [tags]
  }
}

