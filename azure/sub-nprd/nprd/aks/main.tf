# AKS Cluster Configuration for NPRD
# Based on the comprehensive AKS setup briefing

# Data sources
data "azurerm_client_config" "current" {}

# Common tags
locals {
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "DevOps Team"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "Terraform"
    Project     = "AKS Migration"
    Created     = "Terraform"
  }

  # Kubernetes-compliant labels (no spaces, special characters)
  k8s_labels = {
    "app.kubernetes.io/name"       = "aks-nprd"
    "app.kubernetes.io/instance"   = "aks-nprd"
    "app.kubernetes.io/version"    = "1.31.1"
    "app.kubernetes.io/component"  = "kubernetes-cluster"
    "app.kubernetes.io/part-of"    = "AlefEducation"
    "app.kubernetes.io/managed-by" = "terraform"
    "environment"                  = "non-prod"
    "owner"                        = "devops-team"
    "project"                      = "aks-migration"
    "purpose"                      = "nonprod-infrastructure"
    "build"                        = "iac"
    "data-classification"          = "non-pii"
    "crown-jewel"                  = "yes"
    "bia"                          = "medium"
    "modified-by"                  = "terraform"
  }
}

# AKS Cluster
module "aks_cluster" {
  source = "../../../../module/azure/aks"

  # Basic Configuration
  cluster_name        = "aks-nprd"
  resource_group_name = data.azurerm_resource_group.nprd_rg.name
  location            = data.azurerm_resource_group.nprd_rg.location
  dns_prefix          = "aks-nprd"
  kubernetes_version  = "1.31.1"
  sku_tier            = "Premium"

  # Managed Identity Configuration
  create_managed_identity = true
  identity_type           = "UserAssigned"

  # Network Configuration
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  aks_subnet_name      = "subnet-aks"
  system_subnet_name   = "subnet-aks"
  network_plugin       = "azure"
  network_plugin_mode  = "overlay"
  network_policy       = "azure"
  service_cidr         = "172.16.0.0/20"
  dns_service_ip       = "172.16.0.10"
  pod_cidr             = "192.168.0.0/19"
  load_balancer_sku    = "standard"
  outbound_type        = "userDefinedRouting"

  # Private Cluster Configuration
  private_cluster_enabled = true
  private_dns_zone_id     = "System" # Use Azure-managed DNS zone

  # System Node Pool Configuration
  system_node_pool_name         = "systempool"
  system_node_pool_vm_size      = "standard_d4s_v3" # 4 vCPUs, 16 GB RAM - sufficient cache for ephemeral OS
  system_node_pool_min_count    = 1
  system_node_pool_max_count    = 2
  system_node_pool_os_disk_size = 100
  system_node_pool_os_disk_type = "Ephemeral"
  system_node_pool_zones        = ["1"]
  system_node_pool_labels = {
    "nodeType"  = "system"
    "lifecycle" = "OnDemand"
  }
  system_node_pool_taints    = []
  system_node_pool_max_surge = "10%"

  # User Node Pools Configuration
  user_node_pools = {
    "workerz1" = {
      vm_size      = "standard_f8s_v2" # 8 vCPUs, 16 GB RAM - compute-optimized workload
      min_count    = 1
      max_count    = 2
      os_disk_size = 100
      os_disk_type = "Ephemeral"
      zones        = ["1"]
      labels = {
        "nodeType"  = "user"
        "lifecycle" = "OnDemand"
        "zone"      = "1"
        "workload"  = "general"
      }
      taints = []
      tags   = {}
    }
    "workerz2" = {
      vm_size      = "standard_f8s_v2" # 8 vCPUs, 16 GB RAM - compute-optimized workload
      min_count    = 1
      max_count    = 2
      os_disk_size = 100
      os_disk_type = "Ephemeral"
      zones        = ["2"]
      labels = {
        "nodeType"  = "user"
        "lifecycle" = "OnDemand"
        "zone"      = "2"
        "workload"  = "light"
      }
      taints = []
      tags   = {}
    }
    "workerz3" = {
      vm_size      = "standard_f8s_v2" # 8 vCPUs, 16 GB RAM - compute-optimized workload
      min_count    = 1
      max_count    = 2
      os_disk_size = 100
      os_disk_type = "Ephemeral"
      zones        = ["3"]
      labels = {
        "nodeType"  = "user"
        "lifecycle" = "OnDemand"
        "zone"      = "3"
        "workload"  = "memory"
      }
      taints = []
      tags   = {}
    }
  }

  # Node Pool Upgrade Settings
  user_node_pool_max_surge = "10%"

  # RBAC Configuration - Microsoft Entra ID with Kubernetes RBAC
  rbac_enabled           = true
  local_account_disabled = true # Disable local accounts - use Microsoft Entra ID only

  # Azure AD Integration Configuration (Robust Control)
  enable_azure_ad_integration = false
  admin_group_object_ids      = [] # alef-nprd-kubernetes group
  enable_azure_rbac           = false
  enable_kubernetes_rbac      = false

  # ACR Integration
  acr_id               = data.azurerm_container_registry.nprd_acr.id
  assign_acr_pull_role = true

  # Add-ons Configuration
  azure_policy_enabled       = true
  oms_agent_enabled          = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.nprd_law.id

  # Auto-upgrade Configuration
  automatic_channel_upgrade = "stable"

  # Maintenance Window Configuration (matches Azure portal screenshot)
  maintenance_window_day   = "Sunday"
  maintenance_window_hours = [6, 7, 8, 9, 10, 11, 12, 13] # 06:00-14:00 (8 hours)

  # Node Security Configuration
  node_os_channel_upgrade = "NodeImage"
  node_os_upgrade_channel = "NodeImage"

  # Workload Identity
  workload_identity_enabled = true
  oidc_issuer_enabled       = true

  # Key Vault Secrets Provider
  key_vault_secrets_provider_enabled = true

  # Virtual Node Pools
  enable_virtual_node_pools = false
  aci_connector_subnet_name = "subnet-aci"

  # Default Namespace Labels (Configurable from Module Block)
  default_namespace_labels = {
    "environment" = "non-prod"
    "managed-by"  = "terraform"
    "created-by"  = "aks-module"
    "project"     = "AlefEducation"
    "department"  = "engineering"
  }

  # Tags (use Kubernetes-compliant labels)
  tags = local.tags

  # Enable Karpenter
  enable_karpenter = true

  # Enable AKS Diagnostics
  enable_aks_diagnostics = true
  enable_aks_metrics     = true
  aks_diagnostic_log_categories = [
    "kube-apiserver",
    "kube-audit",
    "kube-audit-admin",
    "kube-controller-manager",
    "kube-scheduler",
    "csi-azuredisk-controller",
    "csi-azurefile-controller",
    "csi-snapshot-controller",
    "fleet-member-agent",
    "fleet-member-net-controller-manager",
    "fleet-mcs-controller-manager",
    "cluster-autoscaler"
  ]

  # Remove External Load Balancer
  #remove_external_load_balancer = true

  # Enable Prometheus monitoring integration
  enable_prometheus_monitoring = true
  azure_monitor_workspace_id   = data.azurerm_monitor_workspace.prometheus.id
  existing_dce_id              = data.azurerm_monitor_data_collection_endpoint.prometheus_dce.id
  grafana_principal_id         = data.azurerm_dashboard_grafana.grafana.identity[0].principal_id
  dcr_name_prefix              = "dcr"
  dcr_kind                     = "Linux"
}
