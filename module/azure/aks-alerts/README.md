# AKS Alerts Module

This Terraform module creates comprehensive monitoring alerts for Azure Kubernetes Service (AKS) clusters, including cluster health, node metrics, load balancer status, and VMSS (Virtual Machine Scale Set) metrics.

## Features

- **Cluster Health Alerts**: API server availability, cluster health status
- **Node Metrics**: CPU, memory, and disk pressure monitoring
- **Load Balancer Alerts**: Health probe failures, data path availability, SNAT port exhaustion
- **VMSS Alerts**: CPU and memory critical alerts for node pools
- **Flexible Configuration**: Enable/disable individual alerts with customizable thresholds
- **Multi-Resource Support**: Supports multiple load balancers and VMSS instances

## Usage

```hcl
module "aks_alerts" {
  source = "../../module/azure/aks-alerts"

  aks_cluster_id        = "/subscriptions/.../managedClusters/my-aks-cluster"
  aks_cluster_name      = "my-aks-cluster"
  aks_node_resource_group = "MC_my-aks-cluster_my-aks-cluster_eastus"
  resource_group_name   = "rg-monitoring"
  action_group_id       = "/subscriptions/.../actionGroups/my-action-group"

  enable_alerts = true

  # Load Balancer IDs (optional - can use data source)
  lb_ids = ["/subscriptions/.../loadBalancers/lb-1"]
  lb_names = ["lb-1"]

  # VMSS IDs (optional - can use data source)
  vmss_ids = ["/subscriptions/.../virtualMachineScaleSets/vmss-1"]
  vmss_names = ["vmss-1"]

  alerts = {
    api_server_down = {
      enabled     = true
      threshold   = 1
      severity   = 0
      frequency  = "PT5M"
      window_size = "PT5M"
    }
    node_cpu_pressure = {
      enabled     = true
      threshold   = 80
      severity   = 2
      frequency  = "PT5M"
      window_size = "PT15M"
    }
    node_memory_pressure = {
      enabled     = true
      threshold   = 85
      severity   = 2
      frequency  = "PT5M"
      window_size = "PT15M"
    }
  }

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| aks_cluster_id | The ID of the AKS cluster | string | yes | - |
| aks_cluster_name | The name of the AKS cluster | string | yes | - |
| aks_node_resource_group | The node resource group name for the AKS cluster | string | yes | - |
| resource_group_name | The resource group name where alerts will be created | string | yes | - |
| enable_alerts | Enable monitoring alerts for AKS | bool | no | true |
| action_group_id | Action group ID for alert notifications | string | no | "" |
| lb_id | Load balancer ID for alerts (optional) | string | no | "" |
| lb_name | Load balancer name for alerts (optional) | string | no | "" |
| lb_ids | List of Load Balancer IDs for alerts | list(string) | no | [] |
| lb_names | List of Load Balancer names for alerts | list(string) | no | [] |
| vmss_id | VMSS ID for alerts (optional) | string | no | "" |
| vmss_name | VMSS name for alerts (optional) | string | no | "" |
| vmss_ids | List of VMSS IDs for alerts | list(string) | no | [] |
| vmss_names | List of VMSS names for alerts | list(string) | no | [] |
| alerts | Configuration for AKS alerts | object | no | {} |
| tags | Tags to apply to alert resources | map(string) | no | {} |

### Alerts Configuration

The `alerts` object supports the following alert types:

- **api_server_down**: API server availability alert
- **cluster_unhealthy**: Cluster health status alert
- **node_cpu_pressure**: Node CPU usage alert
- **node_memory_pressure**: Node memory usage alert
- **node_disk_pressure**: Node disk usage alert
- **node_not_ready**: Node not ready status alert
- **lb_health_probe_failed**: Load balancer health probe failure alert
- **lb_data_path_availability**: Load balancer data path availability alert
- **lb_snat_port_exhaustion**: Load balancer SNAT port exhaustion alert
- **lb_snat_ports_high**: Load balancer SNAT ports high usage alert
- **vmss_cpu_critical**: VMSS CPU critical alert
- **vmss_memory_critical**: VMSS memory critical alert

Each alert type supports:
- `enabled`: Enable/disable the alert (bool)
- `threshold`: Alert threshold value (number)
- `severity`: Alert severity (0-4) (number)
- `frequency`: Evaluation frequency (string, e.g., "PT5M")
- `window_size`: Time window size (string, e.g., "PT15M")

## Outputs

| Name | Description |
|------|-------------|
| alert_ids | Map of all created alert resource IDs |

## Examples

### Basic AKS Alerts

```hcl
module "aks_alerts" {
  source = "../../module/azure/aks-alerts"

  aks_cluster_id        = azurerm_kubernetes_cluster.main.id
  aks_cluster_name      = azurerm_kubernetes_cluster.main.name
  aks_node_resource_group = azurerm_kubernetes_cluster.main.node_resource_group
  resource_group_name   = azurerm_resource_group.monitoring.name
  action_group_id       = azurerm_monitor_action_group.main.id

  alerts = {
    node_cpu_pressure = {
      enabled     = true
      threshold   = 80
      severity   = 2
    }
    node_memory_pressure = {
      enabled     = true
      threshold   = 85
      severity   = 2
    }
  }
}
```

### AKS Alerts with Load Balancer Monitoring

```hcl
module "aks_alerts" {
  source = "../../module/azure/aks-alerts"

  aks_cluster_id        = azurerm_kubernetes_cluster.main.id
  aks_cluster_name      = azurerm_kubernetes_cluster.main.name
  aks_node_resource_group = azurerm_kubernetes_cluster.main.node_resource_group
  resource_group_name   = azurerm_resource_group.monitoring.name
  action_group_id       = azurerm_monitor_action_group.main.id

  lb_ids = [azurerm_lb.main.id]
  lb_names = [azurerm_lb.main.name]

  alerts = {
    lb_health_probe_failed = {
      enabled     = true
      threshold   = 50
      severity   = 0
    }
    lb_data_path_availability = {
      enabled     = true
      threshold   = 99
      severity   = 0
    }
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- Alerts are created conditionally based on the `enable_alerts` flag and individual alert `enabled` settings
- Load balancer and VMSS alerts support multiple resources using lists
- Alert names are prefixed with the cluster name to avoid conflicts
- The module uses lifecycle rules to prevent accidental tag modifications
- Severity levels: 0=Critical, 1=Error, 2=Warning, 3=Informational, 4=Verbose
