# Karpenter AKS Plugin Module

This Terraform module deploys Karpenter, an open-source node provisioning project built for Kubernetes, in an Azure Kubernetes Service (AKS) cluster.

## Features

- **Dynamic Node Provisioning**: Automatically provisions and deprovisions nodes based on workload demands
- **Cost Optimization**: Right-sizes nodes to match workload requirements
- **Multi-Instance Type Support**: Automatically selects optimal VM sizes from multiple instance types
- **Spot Instance Support**: Leverages Azure Spot instances for cost savings
- **Custom Node Classes**: Configurable AKSNodeClass for specific workload requirements
- **Managed Identity Integration**: Secure authentication using Azure managed identities
- **Flexible Configuration**: Support for custom NodePool configurations and kubelet settings

## Usage

```hcl
module "karpenter" {
  source = "../../module/azure/aks-plugins/karpenter"

  # Basic Configuration
  enable_karpenter = true
  cluster_name = "aks-example"
  resource_group_name = "rg-example"
  location = "East US"

  # AKS Cluster Information
  aks_cluster_id = module.aks_cluster.cluster_id
  aks_cluster_identity_principal_id = module.aks_cluster.managed_identity_principal_id
  aks_cluster_kube_config_raw = module.aks_cluster.kube_config_raw
  aks_cluster_endpoint = module.aks_cluster.cluster_fqdn

  # Network Configuration
  vnet_id = azurerm_virtual_network.example.id
  aks_subnet_id = azurerm_subnet.aks.id
  vnet_subnet_id = azurerm_subnet.aks.id
  aks_node_resource_group_name = "MC_rg-example_aks-example_eastus"

  # Karpenter Configuration
  karpenter_version = "1.0.0"
  karpenter_namespace = "karpenter"
  karpenter_identity_name = "karpenter-identity"

  # Node Configuration
  vm_size_family = "Standard_D"
  min_cpu = "1"
  min_memory = "2Gi"
  max_pods = "110"
  max_nodes = "10"

  # NodePool Configurations
  nodepool_configs = {
    "general" = {
      name          = "general"
      description   = "General purpose nodes"
      cpu_limit     = "4"
      memory_limit  = "8Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["Standard_D2s_v3", "Standard_D4s_v3", "Standard_D8s_v3"]
      labels = {
        "node-type" = "general"
        "workload"  = "web"
      }
    }
    "compute" = {
      name          = "compute"
      description   = "Compute intensive nodes"
      cpu_limit     = "16"
      memory_limit  = "32Gi"
      capacity_type = "on-demand"
      sku_cpu       = ["8", "16", "32"]
      sku_family    = ["Standard_D8s_v3", "Standard_D16s_v3", "Standard_D32s_v3"]
      labels = {
        "node-type" = "compute"
        "workload"  = "batch"
      }
    }
  }

  # AKSNodeClass Configuration
  create_nodeclass = true
  nodeclass_name = "default"
  image_family = "Ubuntu2204"
  os_disk_size_gb = 128

  # Kubelet Configuration
  cpu_manager_policy = "static"
  cpu_cfs_quota = true
  cpu_cfs_quota_period = "100ms"
  image_gc_high_threshold_percent = 85
  image_gc_low_threshold_percent = 80
  topology_manager_policy = "best-effort"
  container_log_max_size = "50Mi"
  container_log_max_files = 5
  pod_pids_limit = 4096

  # Tags
  environment = "production"
  project = "AlefEducation"
  managed_by = "terraform"
  created_by = "aks-module"
  purpose = "karpenter-node-provisioning"
  component = "karpenter"
  owner = "devops-team"
  bia = "Medium"
  data_tag = "Non-PII"

  tags = {
    Environment = "Production"
    Purpose     = "Node Provisioning"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| enable_karpenter | Enable or disable Karpenter deployment | bool | no |
| cluster_name | The name of the AKS cluster | string | yes |
| resource_group_name | The name of the resource group where the AKS cluster is located | string | yes |
| location | The Azure region where the AKS cluster is located | string | yes |
| aks_cluster_id | The ID of the AKS cluster | string | yes |
| aks_cluster_identity_principal_id | The principal ID of the AKS cluster's Kubelet identity | string | yes |
| aks_cluster_kube_config_raw | The raw kubeconfig of the AKS cluster | string | yes |
| aks_cluster_endpoint | The endpoint of the AKS cluster | string | yes |
| vnet_id | The ID of the Virtual Network where AKS is deployed | string | yes |
| aks_subnet_id | The ID of the subnet where AKS nodes are deployed | string | yes |
| vnet_subnet_id | The ID of the subnet for Karpenter (same as aks_subnet_id) | string | yes |
| aks_node_resource_group_name | The name of the AKS node resource group (MC_* resource group) | string | yes |
| karpenter_identity_name | The name for the user-assigned managed identity for Karpenter | string | no |
| karpenter_version | The version of Karpenter to install | string | no |
| karpenter_values | Path to a YAML file containing Karpenter Helm chart values | string | no |
| karpenter_namespace | The namespace where Karpenter will be installed | string | no |
| vm_size_family | The VM size family for Karpenter to provision | string | no |
| min_cpu | Minimum CPU requested for nodes provisioned by Karpenter | string | no |
| min_memory | Minimum memory requested for nodes provisioned by Karpenter | string | no |
| max_pods | Maximum pods per node for nodes provisioned by Karpenter | string | no |
| max_nodes | Maximum number of nodes Karpenter can provision | string | no |
| priority_class | The Kubernetes PriorityClass to apply to Karpenter-provisioned nodes | string | no |
| taints | Taints to apply to Karpenter-provisioned nodes | map(string) | no |
| labels | Labels to apply to Karpenter-provisioned nodes | map(string) | no |
| annotations | Annotations to apply to Karpenter-provisioned nodes | map(string) | no |
| managed_identity_name | Name of the managed identity for Karpenter | string | no |
| nodepool_configs | Map of NodePool configurations | map(object) | no |
| create_nodeclass | Whether to create AKSNodeClass | bool | no |
| nodeclass_name | Name of the AKSNodeClass | string | no |
| image_family | Image family for the AKSNodeClass | string | no |
| os_disk_size_gb | OS disk size in GB for the AKSNodeClass | number | no |
| environment | Environment tag for the AKSNodeClass | string | no |
| project | Project tag for the AKSNodeClass | string | no |
| managed_by | Managed by tag for the AKSNodeClass | string | no |
| created_by | Created by tag for the AKSNodeClass | string | no |
| purpose | Purpose tag for the AKSNodeClass | string | no |
| component | Component tag for the AKSNodeClass | string | no |
| owner | Owner tag for the AKSNodeClass | string | no |
| bia | BIA tag for the AKSNodeClass | string | no |
| data_tag | Data tag for the AKSNodeClass | string | no |
| cpu_manager_policy | CPU manager policy for kubelet | string | no |
| cpu_cfs_quota | Enable CPU CFS quota for kubelet | bool | no |
| cpu_cfs_quota_period | CPU CFS quota period for kubelet | string | no |
| image_gc_high_threshold_percent | Image garbage collection high threshold percent | number | no |
| image_gc_low_threshold_percent | Image garbage collection low threshold percent | number | no |
| topology_manager_policy | Topology manager policy for kubelet | string | no |
| container_log_max_size | Maximum size of container log files | string | no |
| container_log_max_files | Maximum number of container log files | number | no |
| pod_pids_limit | Pod process ID limit | number | no |
| allowed_unsafe_sysctls | Allowed unsafe sysctls for kubelet | list(string) | no |
| tags | A map of tags to assign to the resources | map(string) | no |

## Outputs

| Name | Description |
|------|-------------|
| karpenter_identity_id | ID of the Karpenter managed identity |
| karpenter_identity_client_id | Client ID of the Karpenter managed identity |
| karpenter_namespace | Namespace where Karpenter is deployed |
| karpenter_nodeclass_name | Name of the AKSNodeClass |
| karpenter_nodepool_configs | NodePool configurations |

## Examples

### Basic Karpenter Setup

```hcl
module "basic_karpenter" {
  source = "../../module/azure/aks-plugins/karpenter"

  enable_karpenter = true
  cluster_name = "aks-example"
  resource_group_name = "rg-example"
  location = "East US"

  aks_cluster_id = module.aks_cluster.cluster_id
  aks_cluster_identity_principal_id = module.aks_cluster.managed_identity_principal_id
  aks_cluster_kube_config_raw = module.aks_cluster.kube_config_raw
  aks_cluster_endpoint = module.aks_cluster.cluster_fqdn

  vnet_id = azurerm_virtual_network.example.id
  aks_subnet_id = azurerm_subnet.aks.id
  vnet_subnet_id = azurerm_subnet.aks.id
  aks_node_resource_group_name = "MC_rg-example_aks-example_eastus"
}
```

### Karpenter with Custom NodePools

```hcl
module "custom_karpenter" {
  source = "../../module/azure/aks-plugins/karpenter"

  enable_karpenter = true
  cluster_name = "aks-example"
  resource_group_name = "rg-example"
  location = "East US"

  aks_cluster_id = module.aks_cluster.cluster_id
  aks_cluster_identity_principal_id = module.aks_cluster.managed_identity_principal_id
  aks_cluster_kube_config_raw = module.aks_cluster.kube_config_raw
  aks_cluster_endpoint = module.aks_cluster.cluster_fqdn

  vnet_id = azurerm_virtual_network.example.id
  aks_subnet_id = azurerm_subnet.aks.id
  vnet_subnet_id = azurerm_subnet.aks.id
  aks_node_resource_group_name = "MC_rg-example_aks-example_eastus"

  nodepool_configs = {
    "web" = {
      name          = "web"
      description   = "Web application nodes"
      cpu_limit     = "2"
      memory_limit  = "4Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4"]
      sku_family    = ["Standard_D2s_v3", "Standard_D4s_v3"]
      labels = {
        "node-type" = "web"
        "workload"  = "frontend"
      }
    }
    "api" = {
      name          = "api"
      description   = "API server nodes"
      cpu_limit     = "8"
      memory_limit  = "16Gi"
      capacity_type = "on-demand"
      sku_cpu       = ["4", "8", "16"]
      sku_family    = ["Standard_D4s_v3", "Standard_D8s_v3", "Standard_D16s_v3"]
      labels = {
        "node-type" = "api"
        "workload"  = "backend"
      }
    }
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |
| helm | >= 2.0 |
| kubernetes | >= 2.0 |

## Notes

- Karpenter requires appropriate RBAC permissions to manage nodes
- The managed identity must have Contributor role on the AKS node resource group
- NodePool configurations define the types of nodes Karpenter can provision
- AKSNodeClass defines the base configuration for provisioned nodes
- Kubelet configuration can be customized for specific workload requirements
- Spot instances can significantly reduce costs for fault-tolerant workloads
