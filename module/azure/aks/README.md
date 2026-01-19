# Azure Kubernetes Service (AKS) Module

This Terraform module creates a comprehensive Azure Kubernetes Service (AKS) cluster with node pools, system components, and advanced configurations.

## Features

- **Comprehensive Node Pools**: System and user node pools with flexible configuration
- **Network Integration**: Azure CNI and kubenet support with custom networking
- **Security**: RBAC, Azure AD integration, and managed identity support
- **Monitoring**: Azure Monitor integration and diagnostic settings
- **Auto-scaling**: Built-in cluster and node pool auto-scaling
- **Add-ons**: Azure Policy, OMS agent, and Key Vault secrets provider
- **Workload Identity**: Support for workload identity and OIDC issuer

## Usage

```hcl
module "aks_cluster" {
  source = "../../module/azure/aks"

  # Basic Configuration
  cluster_name        = "aks-example"
  resource_group_name = "rg-example"
  location           = "East US"
  dns_prefix         = "aks-example"
  kubernetes_version = "1.31.1"

  # Network Configuration
  virtual_network_name = "vnet-example"
  aks_subnet_name     = "subnet-aks"
  system_subnet_name  = "subnet-aks"
  network_plugin      = "azure"
  network_policy      = "azure"
  service_cidr        = "10.205.6.0/24"
  dns_service_ip      = "10.205.6.10"
  pod_cidr           = "10.205.5.0/24"

  # Node Pool Configuration
  system_node_pool_vm_size = "D4s_v3"
  system_node_pool_min_count = 2
  system_node_pool_max_count = 13

  # User Node Pools
  user_node_pools = {
    "worker-1a" = {
      vm_size      = "D4s_v3"
      min_count    = 1
      max_count    = 10
      os_disk_size = 100
      os_disk_type = "Ephemeral"
      zones        = ["1"]
      labels = {
        "nodeType"  = "user"
        "lifecycle" = "OnDemand"
        "zone"      = "1a"
      }
      taints = []
      tags   = {}
    }
  }

  # Security Configuration
  rbac_enabled = true
  identity_type = "UserAssigned"
  create_managed_identity = true

  # Monitoring
  oms_agent_enabled = true
  log_analytics_workspace_id = "/subscriptions/.../workspaces/example"
  
  # Azure Monitor Prometheus Integration
  enable_monitor_metrics = true
  monitor_metrics_annotations_allowed = ["prometheus.io/scrape", "prometheus.io/path", "prometheus.io/port"]
  monitor_metrics_labels_allowed = ["app", "version", "environment"]
  
  # Optional: Full Prometheus monitoring with Data Collection Rules
  enable_prometheus_monitoring = true
  azure_monitor_workspace_id = "/subscriptions/.../providers/Microsoft.Monitor/accounts/example"
  
  # Optional: Use existing Data Collection Endpoint instead of creating new one
  # existing_dce_id = "/subscriptions/.../resourceGroups/.../providers/Microsoft.Insights/dataCollectionEndpoints/example-dce"

  # Add-ons
  azure_policy_enabled = true
  key_vault_secrets_provider_enabled = true

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| cluster_name | Name of the AKS cluster | string | yes |
| resource_group_name | Name of the resource group | string | yes |
| location | Location for the AKS cluster | string | no |
| dns_prefix | DNS prefix for the AKS cluster | string | yes |
| kubernetes_version | Kubernetes version for the AKS cluster | string | no |
| sku_tier | SKU tier for the AKS cluster | string | no |
| virtual_network_name | Name of the virtual network | string | yes |
| aks_subnet_name | Name of the AKS subnet | string | no |
| system_subnet_name | Name of the system subnet | string | no |
| network_plugin | Network plugin for AKS | string | no |
| network_policy | Network policy for AKS | string | no |
| network_plugin_mode | Network plugin mode for AKS | string | no |
| service_cidr | CIDR for Kubernetes services | string | no |
| dns_service_ip | IP address for DNS service | string | no |
| pod_cidr | CIDR for Kubernetes pods | string | no |
| load_balancer_sku | SKU for the load balancer | string | no |
| outbound_type | The outbound (egress) routing method | string | no |
| remove_external_load_balancer | Remove the default external load balancer service | bool | no |
| private_cluster_enabled | Enable private cluster | bool | no |
| private_dns_zone_id | Private DNS zone ID for private cluster | string | no |
| system_node_pool_name | Name of the system node pool | string | no |
| system_node_pool_vm_size | VM size for system node pool | string | no |
| system_node_pool_min_count | Minimum number of nodes in system pool | number | no |
| system_node_pool_max_count | Maximum number of nodes in system pool | number | no |
| system_node_pool_os_disk_size | OS disk size for system node pool | number | no |
| system_node_pool_os_disk_type | OS disk type for system node pool | string | no |
| system_node_pool_zones | Availability zones for system node pool | list(string) | no |
| system_node_pool_labels | Labels for system node pool | map(string) | no |
| system_node_pool_taints | Taints for system node pool | list(string) | no |
| system_node_pool_max_surge | Maximum number of nodes that can be added during system node pool upgrade | string | no |
| user_node_pool_max_surge | Maximum number of nodes that can be added during user node pool upgrade | string | no |
| user_node_pools | Configuration for user node pools | map(object) | no |
| rbac_enabled | Enable RBAC | bool | no |
| local_account_disabled | Disable local accounts for AKS cluster | bool | no |
| azure_policy_enabled | Enable Azure Policy addon | bool | no |
| oms_agent_enabled | Enable OMS agent | bool | no |
| log_analytics_workspace_id | Log Analytics workspace ID | string | no |
| automatic_channel_upgrade | Automatic channel upgrade | string | no |
| maintenance_window_day | Maintenance window day | string | no |
| maintenance_window_hours | Maintenance window hours | list(number) | no |
| node_os_channel_upgrade | Node OS channel upgrade | string | no |
| node_os_upgrade_channel | Node OS upgrade channel | string | no |
| workload_identity_enabled | Enable workload identity | bool | no |
| identity_type | Type of identity for AKS cluster | string | no |
| create_managed_identity | Create a new managed identity for AKS | bool | no |
| existing_managed_identity_id | ID of existing managed identity to use | string | no |
| oidc_issuer_enabled | Enable OIDC issuer | bool | no |
| enable_virtual_node_pools | Enable Virtual Node Pools (ACI Connector) | bool | no |
| aci_connector_subnet_name | Name of the subnet for ACI connector | string | no |
| key_vault_secrets_provider_enabled | Enable Key Vault secrets provider | bool | no |
| enable_monitor_metrics | Enable monitor metrics for Azure Managed Prometheus integration | bool | no |
| monitor_metrics_annotations_allowed | Allowed annotations for monitor metrics | list(string) | no |
| monitor_metrics_labels_allowed | Allowed labels for monitor metrics | list(string) | no |
| assign_acr_pull_role | Assign ACR pull role to AKS identity | bool | no |
| acr_id | ACR resource ID | string | no |
| enable_azure_ad_integration | Enable Azure AD integration for AKS cluster | bool | no |
| admin_group_object_ids | List of Azure AD group object IDs for AKS admin access | list(string) | no |
| enable_azure_rbac | Enable Azure RBAC role assignments for admin groups | bool | no |
| enable_karpenter | Enable Karpenter extension for AKS | bool | no |
| enable_aks_diagnostics | Enable diagnostic settings for AKS to Log Analytics | bool | no |
| aks_diagnostic_log_categories | List of log categories to enable for AKS diagnostics | list(string) | no |
| enable_kubernetes_rbac | Enable Kubernetes RBAC ClusterRoleBinding for admin groups | bool | no |
| create_team_namespaces | Enable creation of team namespaces | bool | no |
| team_namespaces | List of team namespaces to create | list(string) | no |
| namespace_labels | Labels to apply to team namespaces | map(string) | no |
| namespace_annotations | Annotations to apply to team namespaces | map(string) | no |
| default_namespace_labels | Default labels to apply to team namespaces | map(string) | no |
| default_namespace_annotations | Default annotations to apply to team namespaces | map(string) | no |
| enable_prometheus_monitoring | Enable Azure Managed Prometheus monitoring for AKS cluster | bool | no |
| azure_monitor_workspace_id | ID of the Azure Monitor workspace for Prometheus | string | no |
| enable_managed_prometheus_dce | Enable Data Collection Endpoint (DCE) for managed Prometheus | bool | no |
| existing_dce_id | ID of an existing Data Collection Endpoint to use instead of creating a new one | string | no |
| dcr_name_prefix | Prefix for the data collection rule name | string | no |
| dce_name_prefix | Prefix for the Data Collection Endpoint name | string | no |
| tags | Tags to apply to resources | map(string) | no |

## Outputs

| Name | Description |
|------|-------------|
| cluster_id | AKS cluster ID |
| cluster_name | AKS cluster name |
| cluster_fqdn | FQDN of the cluster |
| cluster_portal_fqdn | Portal FQDN |
| kube_config | Kubeconfig for the cluster (sensitive) |
| client_key | Client key for kubectl |
| client_certificate | Client certificate |
| cluster_ca_certificate | Cluster CA certificate |
| host | Cluster host |
| managed_identity_principal_id | Managed identity principal ID |
| node_resource_group | Node resource group name |

## Examples

### Basic AKS Cluster

```hcl
module "basic_aks" {
  source = "../../module/azure/aks"

  cluster_name        = "aks-basic"
  resource_group_name = "rg-example"
  location           = "East US"
  dns_prefix         = "aks-basic"
  virtual_network_name = "vnet-example"
}
```

### AKS with Multiple Node Pools

```hcl
module "multi_pool_aks" {
  source = "../../module/azure/aks"

  cluster_name        = "aks-multi-pool"
  resource_group_name = "rg-example"
  location           = "East US"
  dns_prefix         = "aks-multi-pool"
  virtual_network_name = "vnet-example"

  user_node_pools = {
    "general" = {
      vm_size      = "Standard_D2s_v3"
      min_count    = 1
      max_count    = 5
      os_disk_size = 100
      os_disk_type = "Ephemeral"
      zones        = ["1", "2"]
      labels = {
        "nodeType" = "general"
      }
      taints = []
      tags   = {}
    }
    "gpu" = {
      vm_size      = "Standard_NC6s_v3"
      min_count    = 0
      max_count    = 3
      os_disk_size = 200
      os_disk_type = "Managed"
      zones        = ["1"]
      labels = {
        "nodeType" = "gpu"
      }
      taints = ["nvidia.com/gpu=true:NoSchedule"]
      tags   = {}
    }
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 4.0 |
| kubernetes | >= 2.0 |
| kubectl | >= 2.0 |

## Notes

- The module supports both system-assigned and user-assigned managed identities
- Network policies are supported with both Azure and Calico options
- Auto-scaling is available for both cluster and node pools
- Azure AD integration provides enhanced security and access control
- Diagnostic settings are automatically configured for monitoring and logging
