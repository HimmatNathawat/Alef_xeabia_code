# AKS Alerts Module
# Alerts are applied after AKS cluster is created

locals {
  alerts_config = {
    api_server_down = {
      enabled     = true
      threshold   = 0.5
      severity    = 0
      frequency   = "PT5M"
      window_size = "PT5M"
    }

    cluster_unhealthy = {
      enabled     = true
      threshold   = 1
      severity    = 0
      frequency   = "PT5M"
      window_size = "PT5M"
    }

    node_cpu_pressure = {
      enabled     = true
      threshold   = 80
      severity    = 2
      frequency   = "PT5M"
      window_size = "PT15M"
    }

    node_memory_pressure = {
      enabled     = true
      threshold   = 85
      severity    = 2
      frequency   = "PT5M"
      window_size = "PT15M"
    }

    node_disk_pressure = {
      enabled     = true
      threshold   = 85
      severity    = 2
      frequency   = "PT5M"
      window_size = "PT15M"
    }

    node_not_ready = {
      enabled     = true
      threshold   = 10
      severity    = 1
      frequency   = "PT5M"
      window_size = "PT5M"
    }

    # Load Balancer Alerts
    lb_health_probe_failed = {
      enabled     = true
      threshold   = 50
      severity    = 0
      frequency   = "PT5M"
      window_size = "PT5M"
    }

    lb_data_path_availability = {
      enabled     = true
      threshold   = 99
      severity    = 0
      frequency   = "PT5M"
      window_size = "PT5M"
    }

    lb_snat_port_exhaustion = {
      enabled     = true
      threshold   = 90
      severity    = 0
      frequency   = "PT5M"
      window_size = "PT5M"
    }

    lb_snat_ports_high = {
      enabled     = true
      threshold   = 80
      severity    = 2
      frequency   = "PT15M"
      window_size = "PT15M"
    }

    # VMSS Alerts
    vmss_cpu_critical = {
      enabled     = true
      threshold   = 85
      severity    = 0
      frequency   = "PT5M"
      window_size = "PT15M"
    }

    vmss_memory_critical = {
      enabled     = true
      threshold   = 15
      severity    = 0
      frequency   = "PT5M"
      window_size = "PT15M"
    }
  }

  lb_alerts_enabled = try(local.alerts_config.lb_health_probe_failed.enabled, false) || try(local.alerts_config.lb_data_path_availability.enabled, false) || try(local.alerts_config.lb_snat_port_exhaustion.enabled, false) || try(local.alerts_config.lb_snat_ports_high.enabled, false)

  vmss_alerts_enabled = try(local.alerts_config.vmss_cpu_critical.enabled, false) || try(local.alerts_config.vmss_memory_critical.enabled, false)
}

# Get all Load Balancer resources in the node resource group
data "azurerm_resources" "aks_lb_resources" {
  count = local.lb_alerts_enabled ? 1 : 0

  type                = "Microsoft.Network/loadBalancers"
  resource_group_name = module.aks_cluster.node_resource_group
}

# Get all VMSS resources in the node resource group (one per node pool)
data "azurerm_resources" "aks_vmss_resources" {
  count = local.vmss_alerts_enabled ? 1 : 0

  type                = "Microsoft.Compute/virtualMachineScaleSets"
  resource_group_name = module.aks_cluster.node_resource_group
}

module "aks_alerts" {
  source = "../../../../module/azure/aks-alerts"

  # AKS Cluster Information
  aks_cluster_id          = module.aks_cluster.cluster_id
  aks_cluster_name        = module.aks_cluster.cluster_name
  aks_node_resource_group = module.aks_cluster.node_resource_group
  resource_group_name     = data.azurerm_resource_group.qa_rg.name

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  # Alerts Configuration
  alerts = local.alerts_config

  lb_ids     = try(data.azurerm_resources.aks_lb_resources[0].resources[*].id, [])
  lb_names   = try([for r in data.azurerm_resources.aks_lb_resources[0].resources : split("/", r.id)[8]], [])
  vmss_ids   = try(data.azurerm_resources.aks_vmss_resources[0].resources[*].id, [])
  vmss_names = try([for r in data.azurerm_resources.aks_vmss_resources[0].resources : split("/", r.id)[8]], [])

  tags = local.tags

  depends_on = [
    module.aks_cluster,
    module.ingress_controller
  ]
}
