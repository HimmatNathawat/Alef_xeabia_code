# AKS Alerts Module
# Alerts are applied after AKS cluster is created

module "aks_alerts" {
  source = "../../../../module/azure/aks-alerts"

  # AKS Cluster Information
  aks_cluster_id          = module.aks_cluster.cluster_id
  aks_cluster_name        = module.aks_cluster.cluster_name
  aks_node_resource_group = module.aks_cluster.node_resource_group
  resource_group_name     = data.azurerm_resource_group.rg-gcc.name

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  # Alerts Configuration
  alerts = {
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
  }

  tags = local.tags

  depends_on = [
    module.aks_cluster,
    module.ingress_controller
  ]
}
