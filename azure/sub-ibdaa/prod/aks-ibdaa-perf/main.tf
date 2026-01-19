# AKS Cluster Configuration for NPRD
# Based on the comprehensive AKS setup briefing

# Data sources
data "azurerm_client_config" "current" {}

# Common tags
locals {
  tags = {
    Purpose     = "prod-infrastructure"
    Owner       = "DevOps Team"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "Terraform"
    Project     = "AKS Migration"
    Created     = "Terraform"
  }

  # Kubernetes-compliant labels (no spaces, special characters)
  k8s_labels = {
    "app.kubernetes.io/name"       = "aks-ibdaa-perf"
    "app.kubernetes.io/instance"   = "aks-ibdaa-perf"
    "app.kubernetes.io/version"    = "1.33.5"
    "app.kubernetes.io/component"  = "kubernetes-cluster"
    "app.kubernetes.io/part-of"    = "AlefEducation"
    "app.kubernetes.io/managed-by" = "terraform"
    "environment"                  = "prod"
    "owner"                        = "devops-team"
    "project"                      = "aks-migration"
    "purpose"                      = "prod-infrastructure"
    "build"                        = "iac"
    "data-classification"          = "non-pii"
    "crown-jewel"                  = "yes"
    "bia"                          = "medium"
    "modified-by"                  = "terraform"
  }
  managed_namespaces = [
    "aws-observability",
    "kubernetes-dashboard",
    "prod",
    "sand",
    "serverless",
    "ingress-nginx",
    "actions-runner-system",
    "cert-manager",
    "perf",
    "sonarqube"
  ]
}
# AKS Cluster
module "aks_cluster" {
  source = "../../../../module/azure/aks"
  # Basic Configuration
  subscription_id     = "5fcfaf14-6b9b-4eb2-89f7-64301c4b1627"
  cluster_name        = "aks-ibdaa-perf"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-prod.name
  location            = data.azurerm_resource_group.rg-ibdaa-prod.location
  dns_prefix          = "aks-ibdaa-perf"
  kubernetes_version  = "1.33.5"
  sku_tier            = "Premium"

  # Managed Identity Configuration
  create_managed_identity = true

  # Network Configuration
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  aks_subnet_name      = "subnet-aks-perf"
  system_subnet_name   = "subnet-aks-perf"
  network_plugin       = "azure"
  network_plugin_mode  = "overlay"
  network_policy       = "azure"
  service_cidr         = "172.16.0.0/16"
  dns_service_ip       = "172.16.0.10"
  pod_cidr             = "192.168.0.0/16"
  load_balancer_sku    = "standard"
  outbound_type        = "userDefinedRouting"

  # Private Cluster Configuration
  private_cluster_enabled = true
  private_dns_zone_id     = "System" # Use Azure-managed DNS zone
  enable_upgrade_override = true
  force_upgrade_enabled   = false

  # System Node Pool Configuration
  system_node_pool_name         = "syspool"
  system_node_pool_vm_size      = "Standard_D2s_v5" # 2 vCPUs, 8 GB RAM - sufficient cache for ephemeral OS
  system_node_pool_min_count    = 1
  system_node_pool_max_count    = 2
  system_node_pool_os_disk_size = 100
  system_node_pool_os_disk_type = "Managed"
  system_node_pool_zones        = ["1"]
  system_node_pool_labels = {
    "nodeType"  = "system"
    "lifecycle" = "OnDemand"
  }
  system_node_pool_taints    = []
  system_node_pool_max_surge = "10%"
  system_node_pool_enable_auto_scaling = true

  # User Node Pools Configuration
  user_node_pools = {
    "workerz1" = {
      vm_size      = "Standard_D2s_v5" # 2 vCPUs, 8 GB RAM - compute-optimized workload
      min_count    = 1
      max_count    = 2
      os_disk_size = 100
      os_disk_type = "Managed"
      zones        = ["1"]
      labels = {
        "nodeType"  = "user"
        "lifecycle" = "OnDemand"
        "zone"      = "1"
        "workload"  = "general"
      }
      auto_scaling_enabled = true
      taints = []
      tags   = {}
    }
    "workerz2" = {
      vm_size      = "Standard_D2s_v5" # 2 vCPUs, 8 GB RAM - compute-optimized workload
      min_count    = 1
      max_count    = 2
      os_disk_size = 100
      os_disk_type = "Managed"
      zones        = ["2"]
      labels = {
        "nodeType"  = "user"
        "lifecycle" = "OnDemand"
        "zone"      = "2"
        "workload"  = "light"
      }
      auto_scaling_enabled = true
      taints = []
      tags   = {}
    }
    "workerz3" = {
      vm_size      = "Standard_D2s_v5" # 2 vCPUs, 8 GB RAM - compute-optimized workload
      min_count    = 1
      max_count    = 2
      os_disk_size = 100
      os_disk_type = "Managed"
      zones        = ["3"]
      labels = {
        "nodeType"  = "user"
        "lifecycle" = "OnDemand"
        "zone"      = "3"
        "workload"  = "memory"
      }
      auto_scaling_enabled = true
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
  enable_azure_ad_integration = true
  admin_group_object_ids      = data.azuread_groups.aks-admin-group.object_ids
  enable_azure_rbac           = true
  enable_kubernetes_rbac      = false

  # ACR Integration
  acr_id               = data.azurerm_container_registry.acr.id
  assign_acr_pull_role = true

  # Add-ons Configuration
  azure_policy_enabled       = true
  oms_agent_enabled          = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.law.id
  defender_log_analytics_workspace_id = data.azurerm_log_analytics_workspace.law_ibdaa.id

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
    "environment" = "aks-ibdaa-perf"
    "managed-by"  = "terraform"
    "created-by"  = "aks-module"
    "project"     = "AlefEducation"
    "department"  = "engineering"
  }

  # Tags (use Kubernetes-compliant labels)
  tags = local.tags

  # Enable Karpenter
  # enable_karpenter = false

  # Enable AKS Diagnostics
  enable_aks_diagnostics = false
  enable_aks_metrics     = false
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
  //remove_external_load_balancer = true

  # Enable Prometheus monitoring integration
  enable_prometheus_monitoring = true
  azure_monitor_workspace_id   = data.azurerm_monitor_workspace.prometheus.id
  existing_dce_id              = data.azurerm_monitor_data_collection_endpoint.prometheus_dce.id
  grafana_principal_id         = data.azurerm_dashboard_grafana.grafana.identity[0].principal_id
  dcr_name_prefix              = "dcr"
  dcr_kind                     = "Linux"

  dns_link_vnet_ids = [
    data.azurerm_virtual_network.vnet-connectivity.id, data.azurerm_virtual_network.vnet-devops.id
  ]

  # Blob Upload Managed Identity Configuration
  create_blob_upload_identity      = true
  blob_upload_identity_name         = "blob-upload-identity-perf"
  storage_account_id_for_blob_role = data.azurerm_storage_account.ibdaaprod_saapplication.id

  # Blob Upload Federated Identity Credentials
  create_blob_upload_federated_credentials = true
  blob_upload_federated_credentials = {
    "fedcred-ibdaa-perf" = {
      namespace       = "perf"
      service_account = "blob-storage-upload-sa"
    }
  }

   # Prometheus Recording Rules - Enable visualizations for Nodes, Workloads, and Containers
  enable_prometheus_recording_rules = true
  enable_node_recording_rules       = true
  enable_kubernetes_recording_rules = true
  enable_ux_recording_rules         = true
  skip_existing_prometheus_rules    = false

}
