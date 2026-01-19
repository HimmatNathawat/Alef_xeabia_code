# CNI Metrics Helper Module

This Terraform module deploys a custom metrics collection solution for Azure CNI (Container Network Interface) on Azure Kubernetes Service (AKS). The module creates a Kubernetes deployment that collects node metrics using kubectl and stores them for monitoring purposes.

## Features

- **Custom Metrics Collection**: Deploys a lightweight container that collects node information using kubectl
- **Security-First Design**: Implements security best practices with non-root execution and read-only filesystem
- **Resource Optimization**: Configurable resource limits and requests for efficient resource usage
- **Health Monitoring**: Built-in liveness and readiness probes for container health monitoring
- **RBAC Integration**: Proper service account and role-based access control configuration

## Architecture

The module creates the following Kubernetes resources:

- **Deployment**: Runs the CNI metrics collection container
- **Service Account**: Provides identity for the deployment
- **ClusterRole**: Defines permissions for reading node information
- **ClusterRoleBinding**: Binds the service account to the cluster role

## Usage

```hcl
module "cni_metrics_helper" {
  source = "./modules/azure/aks-plugins/cni-metrics-helper"

  # Basic Configuration
  install_cni_metrics_helper = true
  namespace                  = "kube-system"
  cluster_name              = "my-aks-cluster"
  
  # Resource Configuration
  kubectl_image = "mcr.microsoft.com/oss/kubernetes/kubectl@sha256:a6c8a678552ae337c8116e517077a3e0c935f9e60c5f354d7f5e7b6e0e6e5cb9"
  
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
| `install_cni_metrics_helper` | Whether to install CNI Metrics Helper | `bool` | No | `false` |
| `cni_metrics_helper_release_name` | Name of the CNI Metrics Helper Helm release | `string` | No | `"cni-metrics-helper"` |
| `cni_metrics_helper_repository` | CNI Metrics Helper Helm repository URL | `string` | No | `"https://prometheus-community.github.io/helm-charts"` |
| `cni_metrics_helper_version` | CNI Metrics Helper Helm chart version | `string` | No | `"0.1.0"` |
| `namespace` | Kubernetes namespace for CNI Metrics Helper | `string` | No | `"kube-system"` |
| `cni_metrics_helper_values_file` | Path to CNI Metrics Helper values file | `string` | No | `""` |
| `wait_for_deployment` | Wait for deployment to be ready | `bool` | No | `false` |
| `helm_timeout` | Helm deployment timeout in seconds | `number` | No | `300` |
| `force_update` | Force update the Helm release | `bool` | No | `true` |
| `recreate_pods` | Recreate pods during update | `bool` | No | `false` |
| `aks_cluster_dependency` | AKS cluster dependency for module ordering | `any` | Yes | - |
| `kubectl_image` | Kubectl container image with digest for security and integrity | `string` | No | `"mcr.microsoft.com/oss/kubernetes/kubectl@sha256:a6c8a678552ae337c8116e517077a3e0c935f9e60c5f354d7f5e7b6e0e6e5cb9"` |
| `tags` | Tags to apply to resources | `map(string)` | No | `{}` |

## Outputs

| Name | Description |
|------|-------------|
| `cni_metrics_helper_enabled` | Whether CNI Metrics Helper is enabled |
| `cni_metrics_helper_namespace` | Namespace where CNI Metrics Helper is deployed |
| `cni_metrics_helper_release_name` | Name of the CNI Metrics Helper deployment |
| `cni_metrics_helper_status` | Status of the CNI Metrics Helper deployment |
| `cni_metrics_helper_version` | Version of CNI Metrics Helper installed |

## Security Features

- **Non-root Execution**: Container runs as user 65534 (nobody)
- **Read-only Filesystem**: Prevents unauthorized file system modifications
- **Privilege Escalation Prevention**: Disables privilege escalation capabilities
- **Capability Dropping**: Removes all unnecessary Linux capabilities
- **Seccomp Profile**: Uses RuntimeDefault seccomp profile for additional security

## Resource Requirements

The module creates a deployment with the following default resource configuration:

- **CPU Request**: 50m
- **CPU Limit**: 100m
- **Memory Request**: 64Mi
- **Memory Limit**: 128Mi

## Monitoring

The deployment includes built-in health checks:

- **Liveness Probe**: Checks if the kubectl process is running
- **Readiness Probe**: Verifies that node data collection is working

## Dependencies

- Azure Kubernetes Service (AKS) cluster
- Kubernetes provider configured with cluster access
- Helm provider for chart deployment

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
module "cni_metrics_helper" {
  source = "./modules/azure/aks-plugins/cni-metrics-helper"

  install_cni_metrics_helper = true
  namespace                  = "kube-system"
  aks_cluster_dependency    = module.aks_cluster.aks_cluster_id
}
```

### Custom Configuration

```hcl
module "cni_metrics_helper" {
  source = "./modules/azure/aks-plugins/cni-metrics-helper"

  install_cni_metrics_helper = true
  namespace                  = "monitoring"
  wait_for_deployment       = true
  helm_timeout             = 600
  
  kubectl_image = "mcr.microsoft.com/oss/kubernetes/kubectl:v1.28.3"
  
  aks_cluster_dependency = module.aks_cluster.aks_cluster_id

  tags = {
    Environment = "production"
    Team        = "platform"
    Project     = "monitoring"
  }
}
```

## Troubleshooting

### Common Issues

1. **Permission Denied**: Ensure the service account has proper RBAC permissions
2. **Image Pull Errors**: Verify the kubectl image is accessible from the cluster
3. **Deployment Timeout**: Increase the `helm_timeout` value for slower environments

### Debugging

To debug the CNI Metrics Helper deployment:

```bash
# Check deployment status
kubectl get deployment cni-metrics-helper -n kube-system

# View pod logs
kubectl logs -l app=cni-metrics-helper -n kube-system

# Check service account permissions
kubectl auth can-i get nodes --as=system:serviceaccount:kube-system:cni-metrics-helper
```

## License

This module is part of the Azure AKS Terraform modules collection and follows the same licensing terms as the parent project.
