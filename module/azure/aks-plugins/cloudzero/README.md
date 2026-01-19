# CloudZero Module

This Terraform module deploys the CloudZero agent on Azure Kubernetes Service (AKS) using Helm. CloudZero is a cloud cost intelligence platform that provides real-time cost monitoring, optimization recommendations, and automated cost controls for cloud infrastructure.

## Features

- **Real-time Cost Monitoring**: Continuous monitoring of cloud costs and resource usage
- **Cost Optimization**: Automated recommendations for cost savings
- **Resource Attribution**: Detailed cost attribution to teams, projects, and applications
- **Anomaly Detection**: Automatic detection of unusual spending patterns
- **Budget Alerts**: Configurable budget alerts and notifications
- **Multi-Cloud Support**: Support for Azure, AWS, and GCP
- **Security-First Design**: Implements security best practices and RBAC
- **Monitoring Ready**: Prometheus metrics and health checks

## Architecture

The module creates the following Kubernetes resources:

- **Namespace**: Dedicated namespace for CloudZero agent
- **Helm Release**: Deploys CloudZero agent using official Helm chart
- **Deployment**: Main CloudZero agent application
- **Service Account**: Provides identity for the agent
- **RBAC**: Role-based access control for secure operations
- **ConfigMap**: Configuration for the agent
- **Secret**: Secure storage for API keys and credentials

## Usage

```hcl
module "cloudzero" {
  source = "./modules/azure/aks-plugins/cloudzero"

  # Basic Configuration
  install_cloudzero_agent = true
  cluster_name           = "my-aks-cluster"
  azure_subscription_id  = "your-subscription-id"
  azure_region          = "East US"
  
  # CloudZero Configuration
  cloudzero_api_key = "your-cloudzero-api-key"
  cloudzero_namespace = "cloudzero"
  
  # Azure Configuration
  azure_tenant_id = "your-tenant-id"
  azure_resource_group = "my-resource-group"
  azure_use_managed_identity = true
  azure_managed_identity_client_id = "your-client-id"
  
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
| `install_cloudzero_agent` | Install CloudZero agent | `bool` | No | `false` |
| `aks_cluster_dependency` | AKS cluster dependency to ensure proper ordering | `any` | Yes | - |
| `cloudzero_release_name` | Name of the CloudZero Helm release | `string` | No | `"cloudzero-agent"` |
| `cloudzero_repository` | CloudZero Helm repository URL | `string` | No | `"https://cloudzero.github.io/cloudzero-charts"` |
| `cloudzero_chart_version` | CloudZero Helm chart version | `string` | No | `""` |
| `cloudzero_namespace` | Namespace for CloudZero agent | `string` | No | `"cloudzero"` |
| `create_namespace` | Create namespace if it doesn't exist | `bool` | No | `true` |
| `cloudzero_api_key` | CloudZero API key | `string` | No | `""` |
| `cluster_name` | AKS cluster name | `string` | No | `""` |
| `azure_subscription_id` | Azure subscription ID (used as cloudAccountId) | `string` | No | `""` |
| `azure_region` | Azure region | `string` | No | `""` |
| `create_docker_registry_secret` | Create Docker registry pull secret | `bool` | No | `false` |
| `docker_registry_secret_name` | Name of the Docker registry pull secret | `string` | No | `"dockerregistrypullsecret"` |
| `docker_registry_secret_create` | Create Docker registry pull secret | `bool` | No | `false` |
| `docker_registry_config_json` | Docker registry config JSON for pull secret | `string` | No | `""` |
| `cloudzero_values_file` | Path to CloudZero values YAML file | `string` | No | `""` |
| `wait_for_deployment` | Wait for deployment to complete | `bool` | No | `false` |
| `helm_timeout` | Helm operation timeout in seconds | `number` | No | `300` |
| `force_update` | Force Helm release update | `bool` | No | `true` |
| `replace` | Replace the Helm release if it exists | `bool` | No | `false` |
| `recreate_pods` | Recreate pods on Helm release update | `bool` | No | `false` |
| `azure_tenant_id` | Azure tenant ID | `string` | No | `""` |
| `azure_resource_group` | Azure resource group name | `string` | No | `""` |
| `azure_use_managed_identity` | Use Azure managed identity for authentication | `bool` | No | `false` |
| `azure_managed_identity_client_id` | Azure managed identity client ID | `string` | No | `""` |
| `cloudzero_secret_name` | Name of the CloudZero secret | `string` | No | `"cloudzero-secret"` |
| `cloudzero_secret_create` | Create CloudZero secret | `bool` | No | `true` |
| `agent_image_repository` | CloudZero agent image repository | `string` | No | `"cloudzero/agent"` |
| `agent_image_tag` | CloudZero agent image tag | `string` | No | `"latest"` |
| `agent_image_pull_policy` | CloudZero agent image pull policy | `string` | No | `"IfNotPresent"` |
| `agent_cpu_request` | CloudZero agent CPU request | `string` | No | `"100m"` |
| `agent_memory_request` | CloudZero agent memory request | `string` | No | `"128Mi"` |
| `agent_cpu_limit` | CloudZero agent CPU limit | `string` | No | `"500m"` |
| `agent_memory_limit` | CloudZero agent memory limit | `string` | No | `"512Mi"` |
| `agent_node_selector` | CloudZero agent node selector | `map(string)` | No | `{}` |
| `agent_tolerations` | CloudZero agent tolerations | `list(any)` | No | `[]` |
| `agent_affinity` | CloudZero agent affinity | `map(any)` | No | `{}` |
| `init_cert_job_enabled` | Enable init certificate job | `bool` | No | `true` |
| `init_cert_image_repository` | Init cert job image repository | `string` | No | `"cloudzero/init-cert"` |
| `init_cert_image_tag` | Init cert job image tag | `string` | No | `"latest"` |
| `init_cert_image_pull_policy` | Init cert job image pull policy | `string` | No | `"IfNotPresent"` |
| `init_cert_cpu_request` | Init cert job CPU request | `string` | No | `"50m"` |
| `init_cert_memory_request` | Init cert job memory request | `string` | No | `"64Mi"` |
| `init_cert_cpu_limit` | Init cert job CPU limit | `string` | No | `"200m"` |
| `init_cert_memory_limit` | Init cert job memory limit | `string` | No | `"256Mi"` |
| `init_cert_image_pull_secrets` | Init cert job image pull secrets | `list(any)` | No | `[]` |
| `service_account_create` | Create service account | `bool` | No | `true` |
| `service_account_name` | Service account name | `string` | No | `"cloudzero-agent"` |
| `service_account_annotations` | Service account annotations | `map(string)` | No | `{}` |
| `rbac_create` | Create RBAC resources | `bool` | No | `true` |
| `rbac_rules` | RBAC rules | `list(any)` | No | `[]` |
| `pod_run_as_non_root` | Run pod as non-root user | `bool` | No | `true` |
| `pod_run_as_user` | Pod run as user ID | `number` | No | `1000` |
| `pod_run_as_group` | Pod run as group ID | `number` | No | `1000` |
| `pod_fs_group` | Pod filesystem group ID | `number` | No | `1000` |
| `container_allow_privilege_escalation` | Allow privilege escalation | `bool` | No | `false` |
| `container_read_only_root_filesystem` | Read-only root filesystem | `bool` | No | `true` |
| `container_run_as_non_root` | Container run as non-root | `bool` | No | `true` |
| `container_run_as_user` | Container run as user ID | `number` | No | `1000` |
| `container_capabilities_add` | Container capabilities to add | `list(string)` | No | `[]` |
| `pdb_enabled` | Enable pod disruption budget | `bool` | No | `false` |
| `pdb_min_available` | Minimum available pods | `number` | No | `1` |
| `pdb_max_unavailable` | Maximum unavailable pods | `number` | No | `1` |
| `network_policy_enabled` | Enable network policy | `bool` | No | `false` |
| `network_policy_ingress` | Network policy ingress rules | `list(any)` | No | `[]` |
| `network_policy_egress` | Network policy egress rules | `list(any)` | No | `[]` |
| `monitoring_enabled` | Enable monitoring | `bool` | No | `false` |
| `service_monitor_enabled` | Enable service monitor | `bool` | No | `false` |
| `service_monitor_labels` | Service monitor labels | `map(string)` | No | `{}` |
| `service_monitor_interval` | Service monitor scrape interval | `string` | No | `"30s"` |
| `service_monitor_scrape_timeout` | Service monitor scrape timeout | `string` | No | `"10s"` |
| `prometheus_rule_enabled` | Enable Prometheus rules | `bool` | No | `false` |
| `prometheus_rule_labels` | Prometheus rule labels | `map(string)` | No | `{}` |
| `prometheus_rule_rules` | Prometheus rule rules | `list(any)` | No | `[]` |
| `log_level` | Log level | `string` | No | `"info"` |
| `log_format` | Log format | `string` | No | `"json"` |
| `log_output` | Log output | `string` | No | `"stdout"` |
| `health_check_enabled` | Enable health checks | `bool` | No | `true` |
| `health_check_initial_delay` | Health check initial delay | `number` | No | `30` |
| `health_check_period` | Health check period | `number` | No | `10` |
| `health_check_timeout` | Health check timeout | `number` | No | `5` |
| `health_check_failure_threshold` | Health check failure threshold | `number` | No | `3` |
| `health_check_success_threshold` | Health check success threshold | `number` | No | `1` |
| `metrics_enabled` | Enable metrics | `bool` | No | `false` |
| `metrics_port` | Metrics port | `number` | No | `8080` |
| `metrics_path` | Metrics path | `string` | No | `"/metrics"` |
| `metrics_service_enabled` | Enable metrics service | `bool` | No | `false` |
| `metrics_service_type` | Metrics service type | `string` | No | `"ClusterIP"` |
| `metrics_service_port` | Metrics service port | `number` | No | `8080` |
| `metrics_service_annotations` | Metrics service annotations | `map(string)` | No | `{}` |
| `namespace_create` | Create namespace | `bool` | No | `true` |
| `namespace_labels` | Namespace labels | `map(string)` | No | `{}` |
| `namespace_annotations` | Namespace annotations | `map(string)` | No | `{}` |
| `cost_optimization_enabled` | Enable cost optimization | `bool` | No | `true` |
| `cost_recommendations_enabled` | Enable cost recommendations | `bool` | No | `true` |
| `cost_recommendations_frequency` | Cost recommendations frequency | `string` | No | `"daily"` |
| `cost_alerts_enabled` | Enable cost alerts | `bool` | No | `true` |
| `cost_alerts_thresholds` | Cost alert thresholds | `map(any)` | No | `{}` |
| `data_collection_enabled` | Enable data collection | `bool` | No | `true` |
| `data_collection_frequency` | Data collection frequency | `string` | No | `"5m"` |
| `data_collection_retention` | Data collection retention period | `string` | No | `"30d"` |
| `data_collection_include_namespaces` | Namespaces to include in data collection | `list(string)` | No | `[]` |
| `data_collection_exclude_namespaces` | Namespaces to exclude from data collection | `list(string)` | No | `["kube-system", "kube-public", "kube-node-lease"]` |
| `data_collection_include_labels` | Labels to include in data collection | `map(string)` | No | `{}` |
| `data_collection_exclude_labels` | Labels to exclude from data collection | `map(string)` | No | `{}` |
| `tags` | Tags to apply to resources | `map(string)` | No | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| `cloudzero_enabled` | Whether CloudZero agent is enabled |
| `cloudzero_namespace` | Namespace where CloudZero agent is deployed |
| `cloudzero_release_name` | Name of the CloudZero Helm release |
| `cloudzero_status` | Status of the CloudZero Helm release |
| `cloudzero_version` | Version of CloudZero agent installed |
| `cloudzero_chart_version` | CloudZero Helm chart version |
| `docker_registry_secret_created` | Whether Docker registry pull secret was created |

## Cost Intelligence Features

### Real-time Monitoring
- **Resource Usage Tracking**: Monitor CPU, memory, storage, and network usage
- **Cost Attribution**: Track costs by namespace, pod, and container
- **Spend Analysis**: Analyze spending patterns and trends
- **Budget Tracking**: Monitor spending against budgets

### Optimization Recommendations
- **Right-sizing**: Identify over-provisioned resources
- **Idle Resources**: Find unused or underutilized resources
- **Reserved Instances**: Optimize reserved instance usage
- **Spot Instances**: Identify opportunities for spot instance usage

### Anomaly Detection
- **Spending Spikes**: Detect unusual spending patterns
- **Resource Anomalies**: Identify unusual resource usage
- **Cost Drift**: Monitor cost changes over time
- **Budget Alerts**: Get notified when approaching budget limits

## Azure Integration

### Managed Identity Authentication

```hcl
module "cloudzero" {
  # ... other configuration ...

  azure_use_managed_identity = true
  azure_managed_identity_client_id = "your-managed-identity-client-id"
  azure_tenant_id = "your-tenant-id"
  azure_subscription_id = "your-subscription-id"
}
```

### Service Account Configuration

The module automatically configures the service account with the necessary annotations for Azure Workload Identity:

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: cloudzero-agent
  namespace: cloudzero
  annotations:
    azure.workload.identity/client-id: "your-client-id"
  labels:
    azure.workload.identity/use: "true"
```

## Security Features

- **RBAC Integration**: Proper role-based access control
- **Non-root Execution**: Runs as non-root user
- **Read-only Filesystem**: Prevents unauthorized modifications
- **Capability Dropping**: Removes unnecessary Linux capabilities
- **Seccomp Profile**: Uses RuntimeDefault seccomp profile
- **Network Policies**: Optional network policy support
- **Pod Security Standards**: Implements pod security best practices

## Monitoring Integration

### Prometheus Metrics

```hcl
module "cloudzero" {
  # ... other configuration ...

  monitoring_enabled = true
  service_monitor_enabled = true
  metrics_enabled = true
  metrics_port = 8080
}
```

### Health Checks

The module includes comprehensive health checks:

- **Liveness Probe**: Ensures the agent is running
- **Readiness Probe**: Ensures the agent is ready to serve requests
- **Startup Probe**: Ensures the agent starts properly

## Data Collection Configuration

### Namespace Filtering

```hcl
module "cloudzero" {
  # ... other configuration ...

  data_collection_include_namespaces = ["production", "staging"]
  data_collection_exclude_namespaces = ["kube-system", "kube-public", "kube-node-lease"]
}
```

### Label-based Filtering

```hcl
module "cloudzero" {
  # ... other configuration ...

  data_collection_include_labels = {
    "environment" = "production"
    "team" = "platform"
  }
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
module "cloudzero" {
  source = "./modules/azure/aks-plugins/cloudzero"

  install_cloudzero_agent = true
  cluster_name           = "my-aks-cluster"
  azure_subscription_id  = "your-subscription-id"
  azure_region          = "East US"
  cloudzero_api_key     = "your-cloudzero-api-key"
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

### With Azure Managed Identity

```hcl
module "cloudzero" {
  source = "./modules/azure/aks-plugins/cloudzero"

  install_cloudzero_agent = true
  cluster_name           = "my-aks-cluster"
  azure_subscription_id  = "your-subscription-id"
  azure_region          = "East US"
  azure_tenant_id       = "your-tenant-id"
  azure_resource_group  = "my-resource-group"
  
  # Azure Managed Identity
  azure_use_managed_identity = true
  azure_managed_identity_client_id = "your-client-id"
  
  # Cost Optimization
  cost_optimization_enabled = true
  cost_recommendations_enabled = true
  cost_alerts_enabled = true
  
  # Monitoring
  monitoring_enabled = true
  service_monitor_enabled = true
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

### With Custom Configuration

```hcl
module "cloudzero" {
  source = "./modules/azure/aks-plugins/cloudzero"

  install_cloudzero_agent = true
  cluster_name           = "my-aks-cluster"
  azure_subscription_id  = "your-subscription-id"
  azure_region          = "East US"
  
  # Custom configuration
  cloudzero_values_file = "./cloudzero-values.yaml"
  
  # Resource limits
  agent_cpu_request = "200m"
  agent_memory_request = "256Mi"
  agent_cpu_limit = "1000m"
  agent_memory_limit = "1Gi"
  
  # Data collection
  data_collection_frequency = "1m"
  data_collection_retention = "90d"
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id
}
```

## Troubleshooting

### Common Issues

1. **API Key Issues**: Verify CloudZero API key is correct and has proper permissions
2. **Azure Authentication**: Check managed identity configuration and permissions
3. **Data Collection**: Verify namespace and label filters are correct
4. **Resource Limits**: Check if agent has sufficient resources

### Debugging

To debug CloudZero agent:

```bash
# Check deployment status
kubectl get deployment -n cloudzero

# Check pod logs
kubectl logs -n cloudzero -l app.kubernetes.io/name=cloudzero-agent

# Check service account
kubectl get serviceaccount -n cloudzero

# Check RBAC
kubectl get clusterrole cloudzero-agent
kubectl get clusterrolebinding cloudzero-agent
```

### Metrics Verification

```bash
# Check metrics endpoint
kubectl port-forward -n cloudzero svc/cloudzero-agent 8080:8080
curl http://localhost:8080/metrics
```

## Cost Optimization Best Practices

1. **Regular Review**: Review cost reports and recommendations regularly
2. **Right-sizing**: Use CloudZero recommendations to right-size resources
3. **Reserved Instances**: Consider reserved instances for predictable workloads
4. **Spot Instances**: Use spot instances for fault-tolerant workloads
5. **Resource Tagging**: Implement consistent resource tagging strategy
6. **Budget Alerts**: Set up budget alerts to prevent overspending

## License

This module is part of the Azure AKS Terraform modules collection and follows the same licensing terms as the parent project.
