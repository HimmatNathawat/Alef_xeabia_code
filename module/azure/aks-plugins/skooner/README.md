# Skooner Module

This Terraform module deploys Skooner (formerly k8dash), a simple Kubernetes dashboard, on Azure Kubernetes Service (AKS) using Helm. Skooner provides a lightweight, web-based interface for managing and monitoring Kubernetes resources without the complexity of the full Kubernetes dashboard.

## Features

- **Lightweight Dashboard**: Simple, fast Kubernetes web interface
- **Resource Management**: View and manage pods, services, deployments, and more
- **Real-time Updates**: Live resource status and metrics
- **RBAC Integration**: Proper role-based access control
- **Ingress Support**: Optional ingress configuration for external access
- **Security-First Design**: Implements security best practices
- **Monitoring Ready**: Prometheus metrics and health checks
- **Customizable**: Extensive configuration options

## Architecture

The module creates the following Kubernetes resources:

- **Namespace**: Dedicated namespace for Skooner
- **Helm Release**: Deploys Skooner using Helm
- **Deployment**: Main Skooner application
- **Service**: Exposes Skooner web interface
- **Ingress** (Optional): External access configuration
- **RBAC**: Service account and permissions
- **ConfigMap** (Optional): Custom configuration
- **Secret** (Optional): Sensitive configuration data

## Usage

```hcl
module "skooner" {
  source = "./modules/azure/aks-plugins/skooner"

  # Basic Configuration
  enable_skooner = true
  cluster_name  = "my-aks-cluster"
  resource_group_name = "my-resource-group"
  namespace     = "skooner"
  
  # Skooner Configuration
  skooner_version = "0.0.1"
  replica_count  = 2
  
  # Ingress Configuration
  ingress_enabled = true
  ingress_host    = "skooner.example.com"
  ingress_class_name = "nginx"
  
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
| `enable_skooner` | Enable Skooner deployment | `bool` | No | `false` |
| `skooner_release_name` | Name of the Skooner Helm release | `string` | No | `"skooner"` |
| `skooner_helm_repo_name` | Skooner Helm repository name | `string` | No | `"skooner"` |
| `skooner_version` | Skooner Helm chart version | `string` | No | `"0.0.1"` |
| `skooner_values_file` | Path to custom Skooner values file | `string` | No | `""` |
| `namespace` | Kubernetes namespace for Skooner | `string` | No | `"skooner"` |
| `replica_count` | Number of Skooner replicas | `number` | No | `1` |
| `image_repository` | Skooner image repository | `string` | No | `"skooner/skooner"` |
| `image_tag` | Skooner image tag | `string` | No | `"latest"` |
| `image_pull_policy` | Image pull policy | `string` | No | `"IfNotPresent"` |
| `image_pull_secrets` | Image pull secrets | `list(any)` | No | `[]` |
| `service_type` | Service type | `string` | No | `"ClusterIP"` |
| `service_port` | Service port | `number` | No | `80` |
| `service_target_port` | Service target port | `number` | No | `3000` |
| `service_annotations` | Service annotations | `map(string)` | No | `{}` |
| `ingress_enabled` | Enable ingress | `bool` | No | `false` |
| `ingress_class_name` | Ingress class name | `string` | No | `"nginx"` |
| `ingress_annotations` | Ingress annotations | `map(string)` | No | `{}` |
| `ingress_host` | Ingress host | `string` | No | `""` |
| `ingress_path` | Ingress path | `string` | No | `"/"` |
| `ingress_path_type` | Ingress path type | `string` | No | `"Prefix"` |
| `ingress_tls` | Ingress TLS configuration | `list(any)` | No | `[]` |
| `resources_limits_cpu` | CPU limits | `string` | No | `"500m"` |
| `resources_limits_memory` | Memory limits | `string` | No | `"512Mi"` |
| `resources_requests_cpu` | CPU requests | `string` | No | `"100m"` |
| `resources_requests_memory` | Memory requests | `string` | No | `"128Mi"` |
| `node_selector` | Node selector | `map(string)` | No | `{}` |
| `tolerations` | Tolerations | `list(any)` | No | `[]` |
| `affinity` | Affinity | `map(any)` | No | `{}` |
| `security_context_run_as_non_root` | Run as non-root in security context | `bool` | No | `true` |
| `security_context_run_as_user` | User ID for security context | `number` | No | `1000` |
| `security_context_run_as_group` | Group ID for security context | `number` | No | `1000` |
| `security_context_fs_group` | FS group for security context | `number` | No | `1000` |
| `pod_security_context_run_as_non_root` | Run as non-root in pod security context | `bool` | No | `true` |
| `pod_security_context_run_as_user` | User ID for pod security context | `number` | No | `1000` |
| `pod_security_context_run_as_group` | Group ID for pod security context | `number` | No | `1000` |
| `pod_security_context_fs_group` | FS group for pod security context | `number` | No | `1000` |
| `service_account_create` | Create service account | `bool` | No | `true` |
| `service_account_name` | Service account name | `string` | No | `"skooner"` |
| `service_account_annotations` | Service account annotations | `map(string)` | No | `{}` |
| `rbac_create` | Create RBAC resources | `bool` | No | `true` |
| `pod_disruption_budget_enabled` | Enable pod disruption budget | `bool` | No | `false` |
| `pod_disruption_budget_min_available` | PDB minimum available | `number` | No | `1` |
| `pod_disruption_budget_max_unavailable` | PDB maximum unavailable | `number` | No | `1` |
| `network_policy_enabled` | Enable network policy | `bool` | No | `false` |
| `network_policy_ingress` | Network policy ingress rules | `list(any)` | No | `[]` |
| `network_policy_egress` | Network policy egress rules | `list(any)` | No | `[]` |
| `monitoring_enabled` | Enable monitoring | `bool` | No | `false` |
| `service_monitor_enabled` | Enable service monitor | `bool` | No | `false` |
| `service_monitor_namespace` | Service monitor namespace | `string` | No | `""` |
| `service_monitor_labels` | Service monitor labels | `map(string)` | No | `{}` |
| `service_monitor_interval` | Service monitor interval | `string` | No | `"30s"` |
| `service_monitor_scrape_timeout` | Service monitor scrape timeout | `string` | No | `"10s"` |
| `health_check_enabled` | Enable health checks | `bool` | No | `true` |
| `health_check_initial_delay_seconds` | Health check initial delay in seconds | `number` | No | `30` |
| `health_check_period_seconds` | Health check period in seconds | `number` | No | `10` |
| `health_check_timeout_seconds` | Health check timeout in seconds | `number` | No | `5` |
| `health_check_failure_threshold` | Health check failure threshold | `number` | No | `3` |
| `health_check_success_threshold` | Health check success threshold | `number` | No | `1` |
| `liveness_probe_enabled` | Enable liveness probe | `bool` | No | `true` |
| `liveness_probe_initial_delay_seconds` | Liveness probe initial delay in seconds | `number` | No | `30` |
| `liveness_probe_period_seconds` | Liveness probe period in seconds | `number` | No | `10` |
| `liveness_probe_timeout_seconds` | Liveness probe timeout in seconds | `number` | No | `5` |
| `liveness_probe_failure_threshold` | Liveness probe failure threshold | `number` | No | `3` |
| `liveness_probe_success_threshold` | Liveness probe success threshold | `number` | No | `1` |
| `readiness_probe_enabled` | Enable readiness probe | `bool` | No | `true` |
| `readiness_probe_initial_delay_seconds` | Readiness probe initial delay in seconds | `number` | No | `10` |
| `readiness_probe_period_seconds` | Readiness probe period in seconds | `number` | No | `5` |
| `readiness_probe_timeout_seconds` | Readiness probe timeout in seconds | `number` | No | `3` |
| `readiness_probe_failure_threshold` | Readiness probe failure threshold | `number` | No | `3` |
| `readiness_probe_success_threshold` | Readiness probe success threshold | `number` | No | `1` |
| `pod_annotations` | Pod annotations | `map(string)` | No | `{}` |
| `pod_labels` | Pod labels | `map(string)` | No | `{}` |
| `deployment_strategy` | Deployment strategy | `map(any)` | No | `{}` |
| `deployment_revision_history_limit` | Deployment revision history limit | `number` | No | `10` |
| `deployment_progress_deadline_seconds` | Deployment progress deadline in seconds | `number` | No | `600` |
| `node_env` | Node environment | `string` | No | `"production"` |
| `log_level` | Log level | `string` | No | `"info"` |
| `debug_enabled` | Enable debug mode | `bool` | No | `false` |
| `extra_env` | Extra environment variables | `list(any)` | No | `[]` |
| `extra_volumes` | Extra volumes | `list(any)` | No | `[]` |
| `extra_volume_mounts` | Extra volume mounts | `list(any)` | No | `[]` |
| `extra_args` | Extra arguments | `list(any)` | No | `[]` |
| `configmap_enabled` | Enable configmap | `bool` | No | `false` |
| `configmap_data` | ConfigMap data | `map(string)` | No | `{}` |
| `secret_enabled` | Enable secret | `bool` | No | `false` |
| `secret_data` | Secret data | `map(string)` | No | `{}` |
| `persistence_enabled` | Enable persistence | `bool` | No | `false` |
| `persistence_storage_class` | Storage class for persistence | `string` | No | `""` |
| `persistence_access_mode` | Access mode for persistence | `string` | No | `"ReadWriteOnce"` |
| `persistence_size` | Size for persistence | `string` | No | `"1Gi"` |
| `persistence_annotations` | Annotations for persistence | `map(string)` | No | `{}` |
| `helm_timeout` | Helm timeout in seconds | `number` | No | `300` |
| `helm_wait` | Wait for Helm deployment | `bool` | No | `true` |
| `helm_force_update` | Force update Helm release | `bool` | No | `false` |
| `helm_replace` | Replace Helm release | `bool` | No | `false` |
| `namespace_create` | Create namespace | `bool` | No | `true` |
| `namespace_labels` | Namespace labels | `map(string)` | No | `{}` |
| `namespace_annotations` | Namespace annotations | `map(string)` | No | `{}` |
| `azure_enabled` | Enable Azure features | `bool` | No | `true` |
| `azure_subscription_id` | Azure subscription ID | `string` | No | `""` |
| `azure_tenant_id` | Azure tenant ID | `string` | No | `""` |
| `azure_resource_group` | Azure resource group | `string` | No | `""` |
| `azure_cluster_name` | Azure cluster name | `string` | No | `""` |
| `azure_location` | Azure location | `string` | No | `""` |
| `aks_enabled` | Enable AKS features | `bool` | No | `true` |
| `aks_cluster_name` | AKS cluster name | `string` | No | `""` |
| `aks_resource_group` | AKS resource group | `string` | No | `""` |
| `aks_location` | AKS location | `string` | No | `""` |
| `aks_node_resource_group` | AKS node resource group | `string` | No | `""` |
| `skooner_ui_enabled` | Enable Skooner UI | `bool` | No | `true` |
| `skooner_ui_port` | Skooner UI port | `number` | No | `3000` |
| `skooner_ui_path` | Skooner UI path | `string` | No | `"/"` |
| `skooner_api_enabled` | Enable Skooner API | `bool` | No | `true` |
| `skooner_api_port` | Skooner API port | `number` | No | `8080` |
| `skooner_api_path` | Skooner API path | `string` | No | `"/api"` |
| `skooner_auth_enabled` | Enable Skooner authentication | `bool` | No | `false` |
| `skooner_auth_type` | Skooner authentication type | `string` | No | `"none"` |
| `skooner_auth_oidc_enabled` | Enable OIDC authentication | `bool` | No | `false` |
| `skooner_auth_oidc_issuer` | OIDC issuer URL | `string` | No | `""` |
| `skooner_auth_oidc_client_id` | OIDC client ID | `string` | No | `""` |
| `skooner_auth_oidc_client_secret` | OIDC client secret | `string` | No | `""` |
| `skooner_auth_oidc_scopes` | OIDC scopes | `list(string)` | No | `[]` |
| `skooner_rbac_enabled` | Enable Skooner RBAC | `bool` | No | `true` |
| `skooner_rbac_cluster_role` | Skooner cluster role | `string` | No | `"view"` |
| `skooner_rbac_role` | Skooner role | `string` | No | `"view"` |
| `skooner_metrics_enabled` | Enable Skooner metrics | `bool` | No | `false` |
| `skooner_metrics_port` | Skooner metrics port | `number` | No | `9090` |
| `skooner_metrics_path` | Skooner metrics path | `string` | No | `"/metrics"` |
| `skooner_logging_enabled` | Enable Skooner logging | `bool` | No | `true` |
| `skooner_logging_level` | Skooner logging level | `string` | No | `"info"` |
| `skooner_logging_format` | Skooner logging format | `string` | No | `"json"` |
| `skooner_cache_enabled` | Enable Skooner cache | `bool` | No | `true` |
| `skooner_cache_ttl` | Skooner cache TTL | `string` | No | `"5m"` |
| `skooner_cache_max_size` | Skooner cache max size | `number` | No | `1000` |
| `skooner_security_enabled` | Enable Skooner security | `bool` | No | `true` |
| `skooner_security_cors_enabled` | Enable CORS | `bool` | No | `true` |
| `skooner_security_cors_origins` | CORS origins | `list(string)` | No | `["*"]` |
| `skooner_security_cors_methods` | CORS methods | `list(string)` | No | `["GET", "POST", "PUT", "DELETE"]` |
| `skooner_security_cors_headers` | CORS headers | `list(string)` | No | `["*"]` |
| `skooner_security_csrf_enabled` | Enable CSRF protection | `bool` | No | `true` |
| `skooner_security_csrf_secret` | CSRF secret | `string` | No | `""` |
| `skooner_performance_enabled` | Enable Skooner performance features | `bool` | No | `true` |
| `skooner_performance_workers` | Number of workers | `number` | No | `2` |
| `skooner_performance_max_connections` | Max connections | `number` | No | `1000` |
| `skooner_performance_timeout` | Performance timeout | `string` | No | `"30s"` |
| `create_namespace` | Create namespace | `bool` | No | `true` |
| `wait` | Wait for deployment | `bool` | No | `true` |
| `timeout` | Deployment timeout | `number` | No | `300` |
| `replace` | Replace existing resources | `bool` | No | `false` |
| `force_update` | Force update | `bool` | No | `false` |
| `tags` | Tags to apply to resources | `map(string)` | No | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| `skooner_namespace` | Namespace where Skooner is deployed |
| `skooner_release_name` | Name of the Skooner Helm release |
| `skooner_status` | Status of the Skooner deployment |
| `skooner_ingress_host` | Ingress host for Skooner access |

## Features Overview

### Dashboard Capabilities
- **Resource Overview**: View all Kubernetes resources in one place
- **Real-time Status**: Live updates of resource status and health
- **Resource Details**: Detailed information about pods, services, deployments
- **Logs Viewer**: View and download pod logs
- **Terminal Access**: Access pod terminals directly from the UI
- **Resource Management**: Create, edit, and delete resources

### Security Features
- **RBAC Integration**: Proper role-based access control
- **Authentication**: Optional OIDC authentication support
- **CSRF Protection**: Built-in CSRF protection
- **CORS Configuration**: Configurable CORS settings
- **Non-root Execution**: Runs as non-root user
- **Security Context**: Proper security context configuration

### Performance Features
- **Caching**: Built-in caching for improved performance
- **Worker Processes**: Configurable worker processes
- **Connection Pooling**: Optimized connection handling
- **Resource Limits**: Configurable resource limits and requests

## Ingress Configuration

### Basic Ingress

```hcl
module "skooner" {
  # ... other configuration ...

  ingress_enabled = true
  ingress_host    = "skooner.example.com"
  ingress_class_name = "nginx"
  
  ingress_annotations = {
    "nginx.ingress.kubernetes.io/ssl-redirect" = "true"
    "nginx.ingress.kubernetes.io/force-ssl-redirect" = "true"
  }
}
```

### Ingress with TLS

```hcl
module "skooner" {
  # ... other configuration ...

  ingress_enabled = true
  ingress_host    = "skooner.example.com"
  ingress_class_name = "nginx"
  
  ingress_tls = [
    {
      secret_name = "skooner-tls"
      hosts       = ["skooner.example.com"]
    }
  ]
}
```

## Authentication Configuration

### OIDC Authentication

```hcl
module "skooner" {
  # ... other configuration ...

  skooner_auth_enabled = true
  skooner_auth_type = "oidc"
  skooner_auth_oidc_enabled = true
  skooner_auth_oidc_issuer = "https://your-oidc-provider.com"
  skooner_auth_oidc_client_id = "your-client-id"
  skooner_auth_oidc_client_secret = "your-client-secret"
  skooner_auth_oidc_scopes = ["openid", "profile", "email"]
}
```

## Monitoring Integration

### Prometheus Metrics

```hcl
module "skooner" {
  # ... other configuration ...

  monitoring_enabled = true
  service_monitor_enabled = true
  skooner_metrics_enabled = true
  skooner_metrics_port = 9090
}
```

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
module "skooner" {
  source = "./modules/azure/aks-plugins/skooner"

  enable_skooner = true
  cluster_name  = "my-aks-cluster"
  resource_group_name = "my-resource-group"
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

### With Ingress

```hcl
module "skooner" {
  source = "./modules/azure/aks-plugins/skooner"

  enable_skooner = true
  cluster_name  = "my-aks-cluster"
  resource_group_name = "my-resource-group"
  
  # Ingress
  ingress_enabled = true
  ingress_host    = "skooner.example.com"
  ingress_class_name = "nginx"
  
  # Security
  skooner_auth_enabled = true
  skooner_auth_type = "oidc"
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

### With Custom Configuration

```hcl
module "skooner" {
  source = "./modules/azure/aks-plugins/skooner"

  enable_skooner = true
  cluster_name  = "my-aks-cluster"
  resource_group_name = "my-resource-group"
  
  # Custom configuration
  skooner_values_file = "./skooner-values.yaml"
  
  # Performance
  replica_count = 3
  skooner_performance_workers = 4
  skooner_performance_max_connections = 2000
  
  # Monitoring
  monitoring_enabled = true
  service_monitor_enabled = true
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

## Troubleshooting

### Common Issues

1. **Access Denied**: Check RBAC permissions and service account configuration
2. **Ingress Not Working**: Verify ingress controller and host configuration
3. **Authentication Issues**: Check OIDC configuration and client credentials

### Debugging

To debug Skooner:

```bash
# Check deployment status
kubectl get deployment -n skooner

# Check pod logs
kubectl logs -n skooner -l app.kubernetes.io/name=skooner

# Check service
kubectl get service -n skooner

# Check ingress
kubectl get ingress -n skooner
```

### Access Verification

```bash
# Port forward for testing
kubectl port-forward -n skooner svc/skooner 3000:80

# Test access
curl http://localhost:3000
```

## License

This module is part of the Azure AKS Terraform modules collection and follows the same licensing terms as the parent project.
