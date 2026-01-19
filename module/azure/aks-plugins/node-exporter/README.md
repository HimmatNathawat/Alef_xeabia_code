# Node Exporter Module

This Terraform module deploys Prometheus Node Exporter on Azure Kubernetes Service (AKS) using Helm. Node Exporter is a Prometheus exporter that exposes hardware and operating system metrics from Linux/Unix systems, providing essential monitoring data for Kubernetes nodes.

## Features

- **Node Metrics Collection**: Exposes comprehensive hardware and OS metrics
- **Prometheus Integration**: Native Prometheus metrics endpoint
- **Service Monitor Support**: Automatic Prometheus ServiceMonitor creation
- **Security-First Design**: Implements security best practices
- **Resource Optimization**: Configurable resource limits and requests
- **Host Network Support**: Optional host network access for complete metrics
- **RBAC Integration**: Proper service account and role-based access control

## Architecture

The module creates the following Kubernetes resources:

- **Namespace**: Dedicated monitoring namespace
- **Helm Release**: Deploys Node Exporter using official Prometheus Helm chart
- **DaemonSet**: Ensures one exporter pod per node
- **Service**: Exposes metrics endpoint
- **ServiceMonitor** (Optional): Prometheus service discovery configuration
- **RBAC**: Service account and permissions for metrics collection

## Usage

```hcl
module "node_exporter" {
  source = "./modules/azure/aks-plugins/node-exporter"

  # Basic Configuration
  install_node_exporter = true
  cluster_name         = "my-aks-cluster"
  resource_group_name  = "my-resource-group"
  namespace           = "monitoring"
  
  # Node Exporter Configuration
  node_exporter_version = "4.7.1"
  host_network         = true
  host_pid            = true
  host_root_fs_mount  = true
  
  # Monitoring
  enable_service_monitor = true
  service_monitor_namespace = "monitoring"
  
  # Dependencies
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id

  tags = {
    Environment = "production"
    Team        = "platform"
  }
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|----------|---------|
| `install_node_exporter` | Whether to install Node Exporter | `bool` | No | `false` |
| `cluster_name` | AKS cluster name | `string` | Yes | - |
| `resource_group_name` | AKS resource group name | `string` | Yes | - |
| `aks_cluster_dependency` | AKS cluster dependency for module ordering | `any` | Yes | - |
| `helm_release_name` | Name of the Node Exporter Helm release | `string` | No | `"node-exporter"` |
| `node_exporter_version` | Node Exporter Helm chart version | `string` | No | `"4.7.1"` |
| `namespace` | Kubernetes namespace for Node Exporter | `string` | No | `"monitoring"` |
| `create_namespace` | Whether to create the namespace | `bool` | No | `true` |
| `enable_service_monitor` | Enable Prometheus ServiceMonitor | `bool` | No | `false` |
| `service_monitor_namespace` | Namespace for ServiceMonitor | `string` | No | `"monitoring"` |
| `service_monitor_interval` | ServiceMonitor scrape interval | `string` | No | `"30s"` |
| `enable_prometheus_annotations` | Enable Prometheus annotations | `bool` | No | `true` |
| `host_network` | Use host network | `bool` | No | `false` |
| `host_pid` | Use host PID namespace | `bool` | No | `false` |
| `host_root_fs_mount` | Mount host root filesystem | `bool` | No | `false` |
| `tolerations` | Tolerations for DaemonSet pods | `list(any)` | No | `[]` |
| `node_selector` | Node selector for DaemonSet pods | `map(string)` | No | `{}` |
| `resources` | Resource limits and requests | `map(any)` | No | `{}` |
| `security_context` | Security context for containers | `map(any)` | No | `{}` |
| `rbac_enabled` | Enable RBAC | `bool` | No | `true` |
| `service_account_create` | Create service account | `bool` | No | `true` |
| `update_strategy` | DaemonSet update strategy | `map(any)` | No | `{}` |
| `extra_args` | Extra arguments for node-exporter | `list(string)` | No | `[]` |
| `liveness_probe` | Liveness probe configuration | `map(any)` | No | `{}` |
| `readiness_probe` | Readiness probe configuration | `map(any)` | No | `{}` |
| `custom_values_file` | Path to custom values file | `string` | No | `""` |
| `tags` | Tags to apply to resources | `map(string)` | No | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| `node_exporter_installed` | Whether Node Exporter is installed |
| `node_exporter_namespace` | Namespace where Node Exporter is deployed |
| `node_exporter_version` | Version of Node Exporter installed |
| `helm_release_name` | Name of the Helm release |
| `helm_release_status` | Status of the Helm release |
| `service_monitor_enabled` | Whether ServiceMonitor is enabled |
| `service_monitor_namespace` | Namespace for ServiceMonitor |
| `host_network_enabled` | Whether host network is enabled |
| `host_pid_enabled` | Whether host PID namespace is enabled |
| `host_root_fs_mount_enabled` | Whether host root filesystem mount is enabled |
| `rbac_enabled` | Whether RBAC is enabled |
| `service_account_created` | Whether service account was created |
| `resources` | Resource configuration |
| `tags` | Applied tags |

## Metrics Collected

Node Exporter collects a wide range of system metrics including:

### Hardware Metrics
- **CPU**: Usage, frequency, temperature
- **Memory**: Usage, swap, buffers, cache
- **Disk**: I/O, space, read/write operations
- **Network**: Interface statistics, packets, bytes
- **Filesystem**: Mount points, space usage, inodes

### System Metrics
- **Load Average**: 1m, 5m, 15m load averages
- **Processes**: Running, sleeping, zombie processes
- **System Calls**: System call statistics
- **Interrupts**: Hardware and software interrupts
- **Context Switches**: Process context switching

### Custom Metrics
- **Textfile Collector**: Custom metrics from text files
- **Systemd**: Service status and metrics
- **NTP**: Time synchronization status
- **Thermal**: Temperature sensors

## Security Features

- **RBAC Integration**: Proper role-based access control
- **Non-root Execution**: Runs as non-root user when possible
- **Read-only Filesystem**: Prevents unauthorized modifications
- **Capability Dropping**: Removes unnecessary Linux capabilities
- **Seccomp Profile**: Uses RuntimeDefault seccomp profile
- **Host Network Isolation**: Optional host network access for complete metrics

## Resource Requirements

The module creates a DaemonSet with the following default resource configuration:

- **CPU Request**: 100m
- **CPU Limit**: 200m
- **Memory Request**: 180Mi
- **Memory Limit**: 180Mi

## Monitoring Integration

### Prometheus ServiceMonitor

To enable Prometheus monitoring:

```hcl
module "node_exporter" {
  # ... other configuration ...

  enable_service_monitor = true
  service_monitor_namespace = "monitoring"
  service_monitor_interval = "30s"
}
```

### Grafana Dashboards

Node Exporter metrics work with popular Grafana dashboards:
- **Node Exporter Full**: Comprehensive system metrics
- **Kubernetes Cluster Monitoring**: Cluster-wide node metrics
- **Node Exporter for Prometheus Dashboard**: Basic node metrics

## Host Network Configuration

For complete system metrics, enable host network access:

```hcl
module "node_exporter" {
  # ... other configuration ...

  host_network = true
  host_pid     = true
  host_root_fs_mount = true
}
```

**Note**: Host network access provides more comprehensive metrics but may have security implications.

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| helm | ~> 3.0 |
| kubernetes | ~> 2.0 |

## Providers

| Name | Version |
|------|---------|
| helm | ~> 3.0 |
| kubernetes | ~> 2.0 |

## Examples

### Basic Installation

```hcl
module "node_exporter" {
  source = "./modules/azure/aks-plugins/node-exporter"

  install_node_exporter = true
  cluster_name         = "my-aks-cluster"
  resource_group_name  = "my-resource-group"
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

### With Prometheus Monitoring

```hcl
module "node_exporter" {
  source = "./modules/azure/aks-plugins/node-exporter"

  install_node_exporter = true
  cluster_name         = "my-aks-cluster"
  resource_group_name  = "my-resource-group"
  namespace           = "monitoring"
  
  # Monitoring
  enable_service_monitor = true
  service_monitor_namespace = "monitoring"
  enable_prometheus_annotations = true
  
  # Host access for complete metrics
  host_network = true
  host_pid     = true
  host_root_fs_mount = true
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

### With Custom Configuration

```hcl
module "node_exporter" {
  source = "./modules/azure/aks-plugins/node-exporter"

  install_node_exporter = true
  cluster_name         = "my-aks-cluster"
  resource_group_name  = "my-resource-group"
  
  # Custom configuration
  custom_values_file = "./node-exporter-values.yaml"
  
  # Resource limits
  resources = {
    limits = {
      cpu    = "200m"
      memory = "180Mi"
    }
    requests = {
      cpu    = "100m"
      memory = "180Mi"
    }
  }
  
  # Node selector
  node_selector = {
    "kubernetes.io/os" = "linux"
  }
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

### With Tolerations

```hcl
module "node_exporter" {
  source = "./modules/azure/aks-plugins/node-exporter"

  install_node_exporter = true
  cluster_name         = "my-aks-cluster"
  resource_group_name  = "my-resource-group"
  
  # Tolerations for tainted nodes
  tolerations = [
    {
      key    = "node-role.kubernetes.io/master"
      effect = "NoSchedule"
    },
    {
      key    = "node-role.kubernetes.io/control-plane"
      effect = "NoSchedule"
    }
  ]
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

## Troubleshooting

### Common Issues

1. **Permission Denied**: Ensure the service account has proper RBAC permissions
2. **Metrics Not Available**: Check if host network access is enabled for complete metrics
3. **ServiceMonitor Not Working**: Verify Prometheus is configured to watch the correct namespace

### Debugging

To debug Node Exporter:

```bash
# Check DaemonSet status
kubectl get daemonset -n monitoring

# Check pod status
kubectl get pods -n monitoring -l app.kubernetes.io/name=prometheus-node-exporter

# Check metrics endpoint
kubectl port-forward -n monitoring svc/prometheus-node-exporter 9100:9100
curl http://localhost:9100/metrics

# Check ServiceMonitor
kubectl get servicemonitor -n monitoring
```

### Metrics Verification

Verify that metrics are being collected:

```bash
# Check if metrics are available
kubectl exec -n monitoring deployment/prometheus -- wget -qO- http://prometheus-node-exporter.monitoring.svc.cluster.local:9100/metrics | head -20

# Check specific metrics
kubectl exec -n monitoring deployment/prometheus -- wget -qO- http://prometheus-node-exporter.monitoring.svc.cluster.local:9100/metrics | grep "node_cpu_seconds_total"
```

## Custom Metrics

Node Exporter supports custom metrics through the textfile collector:

```yaml
apiVersion: v1
kind: ConfigMap
metadata:
  name: node-exporter-custom-metrics
  namespace: monitoring
data:
  custom_metric.prom: |
    # HELP custom_metric A custom metric
    # TYPE custom_metric gauge
    custom_metric{instance="node1"} 1
```

## License

This module is part of the Azure AKS Terraform modules collection and follows the same licensing terms as the parent project.
