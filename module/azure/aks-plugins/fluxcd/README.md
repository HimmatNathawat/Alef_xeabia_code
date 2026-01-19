# FluxCD AKS Plugin Module

This module provides FluxCD (GitOps) functionality for Azure Kubernetes Service (AKS) clusters. It installs and configures FluxCD with support for multiple GitHub repositories and namespace-based deployments.

## Features

- **FluxCD Installation**: Installs FluxCD using Helm charts
- **Multi-Repository Support**: Supports multiple GitHub repositories
- **Namespace Mapping**: Maps team namespaces to their respective repositories
- **Authentication**: Supports both SSH key and GitHub token authentication
- **Monitoring**: Optional Prometheus monitoring integration
- **Security**: Network policies and RBAC configuration
- **Health Checks**: Built-in health check validation
- **Resource Management**: Configurable resource limits and node selection

## Usage

### Basic Usage

```hcl
module "fluxcd_plugin" {
  source = "../../../../module/azure/aks-plugins/fluxcd"
  
  # AKS Configuration
  cluster_name         = module.aks_cluster.cluster_name
  resource_group_name  = data.azurerm_resource_group.main.name
  aks_cluster_dependency = module.aks_cluster
  
  # GitHub Configuration
  github_organization  = "alef-education"
  github_known_host    = "github.com ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC..."
  
  # Repository Configuration
  repositories = {
    "alef-eye" = {
      url      = "https://github.com/alef-education/alef-eye-apps"
      branch   = "main"
      path     = "./k8s"
      interval = "1m"
    }
    "bigdata" = {
      url      = "https://github.com/alef-education/bigdata-apps"
      branch   = "main"
      path     = "./manifests"
      interval = "2m"
    }
  }
  
  # Namespace Mapping
  namespace_repo_mapping = {
    "alef-eye" = "alef-eye"
    "bigdata"  = "bigdata"
  }
  
  # Team Namespaces from AKS Module
  team_namespaces = module.aks_cluster.team_namespaces
}
```

### Advanced Usage

```hcl
module "fluxcd_plugin" {
  source = "../../../../module/azure/aks-plugins/fluxcd"
  
  # AKS Configuration
  cluster_name         = module.aks_cluster.cluster_name
  resource_group_name  = data.azurerm_resource_group.main.name
  aks_cluster_dependency = module.aks_cluster
  
  # FluxCD Configuration
  install_fluxcd       = true
  fluxcd_version       = "2.0.0"
  fluxcd_sync_version  = "2.0.0"
  fluxcd_namespace     = "flux-system"
  
  # GitHub Configuration
  github_organization  = "alef-education"
  use_ssh_auth        = true
  github_known_host    = "github.com ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC..."
  
  # Repository Configuration
  repositories = {
    "alef-eye" = {
      url      = "https://github.com/alef-education/alef-eye-apps"
      branch   = "main"
      path     = "./k8s"
      interval = "1m"
    }
    "bigdata" = {
      url      = "https://github.com/alef-education/bigdata-apps"
      branch   = "main"
      path     = "./manifests"
      interval = "2m"
    }
    "ccl-e2e" = {
      url      = "https://github.com/alef-education/ccl-e2e-apps"
      branch   = "develop"
      path     = "./deployments"
      interval = "5m"
    }
  }
  
  # Namespace Mapping
  namespace_repo_mapping = {
    "alef-eye" = "alef-eye"
    "bigdata"  = "bigdata"
    "ccl-e2e"  = "ccl-e2e"
  }
  
  # Team Namespaces from AKS Module
  team_namespaces = module.aks_cluster.team_namespaces
  
  # FluxCD Configuration
  fluxcd_config = {
    log_level     = "info"
    log_encoding  = "json"
    watch_all     = true
    cluster_domain = "cluster.local"
  }
  
  # Git Repository Configuration
  git_repo_config = {
    timeout = "20s"
    recurse_submodules = false
    verify_gpg = false
  }
  
  # Kustomization Configuration
  kustomization_config = {
    timeout = "5m"
    retry_interval = "30s"
    prune = true
    wait = true
    force = false
  }
  
  # Health Check Configuration
  health_check = {
    enabled = true
    interval = "30s"
    timeout = "10s"
  }
  
  # Monitoring Configuration
  monitoring = {
    enabled = true
    service_monitor = true
    prometheus_rule = true
  }
  
  # Security Configuration
  security = {
    network_policy = true
    pod_security_standards = true
    rbac = true
  }
  
  # Resource Limits
  resource_limits = {
    cpu_limit = "1000m"
    memory_limit = "1Gi"
    cpu_request = "100m"
    memory_request = "128Mi"
  }
  
  # Node Selection
  node_selector = {
    "kubernetes.io/os" = "linux"
  }
  
  # Tolerations
  tolerations = [
    {
      key      = "node-role.kubernetes.io/master"
      operator = "Exists"
      effect   = "NoSchedule"
    }
  ]
  
  # Tags
  tags = {
    "Environment" = "non-prod"
    "Team"        = "devops"
    "ManagedBy"   = "terraform"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| cluster_name | Name of the AKS cluster | `string` | n/a | yes |
| resource_group_name | Name of the resource group where AKS cluster is located | `string` | n/a | yes |
| aks_cluster_dependency | The AKS cluster module output to ensure dependency | `any` | n/a | yes |
| github_organization | GitHub organization name | `string` | n/a | yes |
| install_fluxcd | Enable FluxCD installation | `bool` | `true` | no |
| fluxcd_version | FluxCD version to install | `string` | `"2.0.0"` | no |
| fluxcd_sync_version | FluxCD sync version | `string` | `"2.0.0"` | no |
| fluxcd_namespace | Namespace for FluxCD installation | `string` | `"flux-system"` | no |
| github_known_host | GitHub known hosts for SSH authentication | `string` | `"github.com ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQC..."` | no |
| github_token | GitHub token for authentication (alternative to SSH) | `string` | `""` | no |
| use_ssh_auth | Use SSH key authentication instead of GitHub token | `bool` | `true` | no |
| repositories | Map of repositories per namespace | `map(object)` | `{}` | no |
| namespace_repo_mapping | Map team namespaces to their repositories | `map(string)` | `{}` | no |
| team_namespaces | Team namespaces created by AKS module | `map(any)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| fluxcd_installed | Whether FluxCD has been installed |
| fluxcd_namespace | FluxCD system namespace |
| fluxcd_version | Installed FluxCD version |
| git_repositories | Created GitRepository resources |
| kustomizations | Created Kustomization resources |
| namespace_repo_mapping | Mapping of namespaces to their repositories |
| monitoring_enabled | Whether monitoring is enabled |
| security_enabled | Whether security features are enabled |

## Repository Structure

Each GitHub repository should follow this structure:

```
repository-name/
├── k8s/                    # or ./manifests/ or ./deployments/
│   ├── namespace.yaml
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── configmap.yaml
│   └── kustomization.yaml
└── README.md
```

## Authentication

### SSH Key Authentication (Recommended)

1. The module generates SSH keys automatically
2. Add the public key to your GitHub repository as a deploy key
3. Set `use_ssh_auth = true` (default)

### GitHub Token Authentication

1. Create a GitHub personal access token
2. Set `use_ssh_auth = false`
3. Provide the token in `github_token` variable

## Monitoring

The module supports Prometheus monitoring:

- **ServiceMonitor**: Automatically created if monitoring is enabled
- **PrometheusRule**: Includes alerts for FluxCD components
- **Metrics**: Available at `/metrics` endpoint

## Security

Security features include:

- **NetworkPolicy**: Restricts network access to FluxCD components
- **RBAC**: Proper role-based access control
- **Pod Security Standards**: Enforces security policies

## Health Checks

Built-in health checks monitor:

- GitRepository readiness
- Kustomization readiness
- Deployment health in target namespaces

## Troubleshooting

### Common Issues

1. **Namespace not found**: Ensure team namespaces are created by AKS module
2. **Repository access denied**: Check SSH key or GitHub token permissions
3. **Kustomization failed**: Verify repository structure and kustomization.yaml

### Debugging

```bash
# Check FluxCD status
kubectl get pods -n flux-system

# Check GitRepository status
kubectl get gitrepositories -n flux-system

# Check Kustomization status
kubectl get kustomizations -n flux-system

# View logs
kubectl logs -n flux-system deployment/fluxcd-source-controller
kubectl logs -n flux-system deployment/fluxcd-kustomize-controller
```

## Examples

See the `examples/` directory for complete usage examples.

## License

This module is licensed under the MIT License.
