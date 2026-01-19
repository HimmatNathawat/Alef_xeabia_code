# AKS cluster Configuration for QA Environment

# Data sources
data "azurerm_client_config" "current" {}

locals {
  tags = {
    Purpose     = "qa-infrastructure"
    Owner       = "DevOps Team"
    Build       = "IAC"
    Environment = "QA Environment"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "Terraform"
    BIA         = "Medium"
    Project     = "AKS Migration"
    Created     = "Terraform"
  }

  k8s_labels = {
    "app.kubernetes.io/name"       = "aks-ccl-qa"
    "app.kubernetes.io/instance"   = "aks-ccl-qa"
    "app.kubernetes.io/version"    = "1.33.5"
    "app.kubernetes.io/component"  = "kubernetes-cluster"
    "app.kubernetes.io/part-of"    = "AlefEducation"
    "app.kubernetes.io/managed-by" = "terraform"

    "Environment"         = "qa"
    "Owner"               = "devops-team"
    "Project"             = "aks-migration"
    "Purpose"             = "qa-infrastructure"
    "Build"               = "iac"
    "Data-classification" = "non-pii"
    "CrownJewel"          = "yes"
    "BIA"                 = "medium"
    "ModifiedBy"          = "terraform"
    "Cost_Center"         = "QA001"
    "Created"             = "Terraform"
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
    "monitoring"
  ]
}

# AKS Cluster
module "aks_cluster" {
  source = "../../../../module/azure/aks"

  cluster_name        = "aks-ccl-qa"
  resource_group_name = data.azurerm_resource_group.qa_rg.name
  location            = data.azurerm_resource_group.qa_rg.location
  dns_prefix          = "aks-ccl-qa"
  kubernetes_version  = "1.33.5"
  sku_tier            = "Premium"
  subscription_id     = "843c0b86-b0e0-4477-8a7c-e0d4009f8002"

  create_managed_identity = true
  identity_type           = "UserAssigned"

  # Network configuration
  virtual_network_name = data.azurerm_virtual_network.qa_vnet.name
  aks_subnet_name      = data.azurerm_subnet.qa_aks_subnet.name
  system_subnet_name   = data.azurerm_subnet.qa_aks_subnet.name

  network_plugin      = "azure"
  network_plugin_mode = "overlay"
  network_policy      = "azure"

  service_cidr   = "172.16.0.0/16"
  dns_service_ip = "172.16.0.10"
  pod_cidr       = "192.168.0.0/16"

  load_balancer_sku = "standard"
  outbound_type     = "userDefinedRouting"

  private_cluster_enabled = true
  private_dns_zone_id     = "System"

  # ------------------------------------------------
  # SYSTEM NODE POOL (node count preserved)
  # ------------------------------------------------
  system_node_pool_name                = "systempool"
  system_node_pool_vm_size             = "Standard_F8s_v2"
  system_node_pool_min_count           = 1
  system_node_pool_max_count           = 3
  system_node_pool_os_disk_size        = 128
  system_node_pool_os_disk_type        = "Ephemeral"
  system_node_pool_enable_auto_scaling = true
  system_node_pool_max_pods            = 250
  system_node_pool_zones               = ["1", "2", "3"]

  system_node_pool_labels = {
    nodeType  = "system"
    lifecycle = "OnDemand"
  }

  system_node_pool_taints                      = []
  system_node_pool_max_surge                   = "10%"
  system_node_pool_temporary_name_for_rotation = "syspooltmp"
  system_node_pool_orchestration_version       = "1.33.5"

  # ------------------------------------------------
  # USER NODE POOLS (UPDATED WITH tags = {})
  # ------------------------------------------------
  user_node_pools = {
    workerz1 = {
      vm_size              = "Standard_F8s_v2"
      min_count            = 1
      max_count            = 3
      auto_scaling_enabled = true
      os_disk_size         = 100
      os_disk_type         = "Managed"
      zones                = ["1"]
      max_pods             = 250

      temporary_name_for_rotation = "wz1tmp"

      labels = {
        lifecycle     = "OnDemand"
        zone          = "1"
        workload-type = "ccl-perf"
      }

      taints = []
      tags   = {} # <--- REQUIRED
    }

    workerz2 = {
      vm_size              = "Standard_F8s_v2"
      min_count            = 1
      max_count            = 3
      auto_scaling_enabled = true
      os_disk_size         = 100
      os_disk_type         = "Managed"
      zones                = ["2"]
      max_pods             = 250

      temporary_name_for_rotation = "wz2tmp"

      labels = {
        lifecycle     = "OnDemand"
        zone          = "2"
        workload-type = "ccl-perf"
      }

      taints = []
      tags   = {} # <--- REQUIRED
    }

    workerz3 = {
      vm_size              = "Standard_F8s_v2"
      min_count            = 1
      max_count            = 3
      auto_scaling_enabled = true
      os_disk_size         = 100
      os_disk_type         = "Managed"
      zones                = ["3"]
      max_pods             = 250

      temporary_name_for_rotation = "wz3tmp"

      labels = {
        lifecycle     = "OnDemand"
        zone          = "3"
        workload-type = "ccl-perf"
      }

      taints = []
      tags   = {} # <--- REQUIRED
    }
  }

  user_node_pool_max_surge             = "10%"
  user_node_pool_orchestration_version = "1.33.5"

  # RBAC / Azure AD
  rbac_enabled                = true
  local_account_disabled      = true
  enable_azure_ad_integration = true
  enable_kubernetes_rbac      = false
  enable_azure_rbac           = true
  admin_group_object_ids      = values(module.aks_azuread_groups.group_object_ids)

  # ACR
  acr_id               = data.azurerm_container_registry.devops_acr.id
  assign_acr_pull_role = true

  # Add-ons
  azure_policy_enabled       = true
  oms_agent_enabled          = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.qa_law.id

  # Automatic upgrade configuration - Enable with patch (recommended)
  automatic_channel_upgrade = "patch"

  # Maintenance window configuration
  maintenance_window_day   = "Sunday"
  maintenance_window_hours = [6, 7, 8, 9, 10, 11, 12, 13]

  # Automatic upgrade scheduler - Every week on Sunday
  upgrade_frequency_cluster  = "Weekly"
  upgrade_interval_cluster   = 1
  upgrade_day_cluster        = "Sunday"
  upgrade_start_time_cluster = "00:00"
  upgrade_utc_cluster        = "+00:00"
  upgrade_duration_cluster   = 4

  # Node security channel type - Node Image
  node_os_channel_upgrade = "NodeImage"
  node_os_upgrade_channel = "NodeImage"

  # Node OS security channel scheduler - Every week on Sunday
  upgrade_frequency_nodes  = "Weekly"
  upgrade_interval_nodes   = 1
  upgrade_day_nodes        = "Sunday"
  upgrade_start_time_nodes = "00:00"
  upgrade_utc_nodes        = "+00:00"
  upgrade_duration_nodes   = 4

  workload_identity_enabled = true
  oidc_issuer_enabled       = true

  key_vault_secrets_provider_enabled = true

  enable_virtual_node_pools = false

  default_namespace_labels = {
    environment = "qa"
    managed-by  = "terraform"
    created-by  = "aks-module"
    project     = "AlefEducation"
    department  = "engineering"
  }

  tags = local.tags

  enable_aks_diagnostics = true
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

  # Prometheus Recording Rules - Enable visualizations for Nodes, Workloads, and Containers
  enable_prometheus_recording_rules = true
  enable_node_recording_rules       = true
  enable_kubernetes_recording_rules = true
  enable_ux_recording_rules         = true
  skip_existing_prometheus_rules    = false

  #assign_managed_identity_to_vmss = true
  defender_log_analytics_workspace_id = data.azurerm_log_analytics_workspace.defender_law.id
  # -------------------------------------------------------
  # PROMETHEUS + GRAFANA (shared DCE – correct configuration)
  # -------------------------------------------------------
  enable_prometheus_monitoring  = true
  enable_managed_prometheus_dce = false

  azure_monitor_workspace_id = data.azurerm_monitor_workspace.prometheus.id
  existing_dce_id            = data.azurerm_monitor_data_collection_endpoint.prometheus_dce.id
  grafana_principal_id       = data.azurerm_dashboard_grafana.grafana.identity[0].principal_id

  dcr_name_prefix = "dcr"
  dcr_kind        = "Linux"

  enable_monitor_metrics         = true
  monitor_metrics_labels_allowed = ["app", "version", "environment"]
  enable_azure_monitor_profile   = true

  dns_link_vnet_ids = [data.azurerm_virtual_network.vnet-devops.id, data.azurerm_virtual_network.qa_vnet.id]
}

# Azure AD Groups
module "aks_azuread_groups" {
  source = "../../../../module/azure/azuread-groups"

  groups = {
    aks_admins = {
      display_name     = "AKS-Admin-CCL-QA"
      description      = "Azure AD group for AKS cluster administrators"
      security_enabled = true
      mail_enabled     = false
      mail_nickname    = "AKS-Admin-CCL-QA"
    }
  }

  group_members = {
    member1  = { group_key = "aks_admins", member_object_id = "f89ca4c2-d453-48a3-b6ef-cb1ac68d1104" }
    member2  = { group_key = "aks_admins", member_object_id = "8f6d8768-e3e1-439d-9df3-fa7929dcf6ee" }
    member4  = { group_key = "aks_admins", member_object_id = "97d9b3f8-e475-433c-bc87-ca4c1998f513" }
    member5  = { group_key = "aks_admins", member_object_id = "23358229-e111-466c-b32d-3419bd523742" }
    member6  = { group_key = "aks_admins", member_object_id = "df2eebc8-843b-4963-8193-2526f715de14" }
    member7  = { group_key = "aks_admins", member_object_id = "5d04c8ae-4beb-40c3-a473-9d101b80bba8" }
    member8  = { group_key = "aks_admins", member_object_id = "9fd78da0-c5ce-44ec-bd2e-ba140c52a3c5" }
    member9  = { group_key = "aks_admins", member_object_id = "6fc9f0cf-e83f-4dda-9a6f-6e0e8453599b" }
    member10 = { group_key = "aks_admins", member_object_id = "1340d78a-f39f-48ec-8918-d6acd33d96a9" }
  }
}