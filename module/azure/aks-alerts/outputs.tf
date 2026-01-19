# AKS Alerts Module Outputs

output "alert_ids" {
  description = "Map of all created alert resource IDs"
  value = {
    api_server_down      = try(azurerm_monitor_metric_alert.aks_api_server_down[0].id, null)
    cluster_unhealthy     = try(azurerm_monitor_metric_alert.aks_cluster_unhealthy[0].id, null)
    node_cpu_pressure     = try(azurerm_monitor_metric_alert.aks_node_cpu_pressure[0].id, null)
    node_memory_pressure  = try(azurerm_monitor_metric_alert.aks_node_memory_pressure[0].id, null)
    node_disk_pressure    = try(azurerm_monitor_metric_alert.aks_node_disk_pressure[0].id, null)
    node_not_ready        = try(azurerm_monitor_metric_alert.aks_node_not_ready[0].id, null)
    lb_health_probe_failed = { for k, v in azurerm_monitor_metric_alert.lb_health_probe_failed : k => v.id }
    lb_data_path_availability = { for k, v in azurerm_monitor_metric_alert.lb_data_path_availability : k => v.id }
    lb_snat_port_exhaustion = { for k, v in azurerm_monitor_metric_alert.lb_snat_port_exhaustion : k => v.id }
    lb_snat_ports_high = { for k, v in azurerm_monitor_metric_alert.lb_snat_ports_high : k => v.id }
    vmss_cpu_critical = { for k, v in azurerm_monitor_metric_alert.vmss_cpu_critical : k => v.id }
    vmss_memory_critical = { for k, v in azurerm_monitor_metric_alert.vmss_memory_critical : k => v.id }
  }
}

