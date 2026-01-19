#AKS cluster Configuration for QA Environment

#Data sources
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

  # Kubernetes-compliant labels (no spaces, special characters)
  k8s_labels = {
    "app.kubernetes.io/name"       = "aks-int-qa"
    "app.kubernetes.io/instance"   = "aks-int-qa"
    "app.kubernetes.io/version"    = "1.33.5"
    "app.kubernetes.io/component"  = "kubernetes-cluster"
    "app.kubernetes.io/part-of"    = "AlefEducation"
    "app.kubernetes.io/managed-by" = "terraform"
    "Environment"                  = "qa"
    "Owner"                        = "devops-team"
    "Project"                      = "aks-migration"
    "Purpose"                      = "qa-infrastructure"
    "Build"                        = "iac"
    "Data-classification"          = "non-pii"
    "CrownJewel"                   = "yes"
    "BIA"                          = "medium"
    "ModifiedBy"                   = "terraform"
    "Cost_Center"                  = "QA001"
    "Created"                      = "Terraform"
  }
}

module "aks_cluster" {
  source          = "../../../../module/azure/aks"
  subscription_id = data.azurerm_client_config.current.subscription_id

  # Basic Configuration
  cluster_name        = "aks-int-qa"
  resource_group_name = data.azurerm_resource_group.qa_rg.name
  location            = data.azurerm_resource_group.qa_rg.location
  dns_prefix          = "aks-int-qa"
  kubernetes_version  = "1.33.5"
  sku_tier            = "Premium"

  # Managed Identity Configuration
  create_managed_identity = true
  identity_type           = "UserAssigned"

  # Network Configuration
  virtual_network_name = data.azurerm_virtual_network.qa_vnet.name
  aks_subnet_name      = "subnet-aks"
  system_subnet_name   = "subnet-aks"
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

  # System Node Pool Configuration
  system_node_pool_name                = "test"            # Match existing node pool name to avoid replacement. Can be renamed later via node pool rotation.
  system_node_pool_vm_size             = "Standard_F8s_v2" # 4 vCPUs, 16 GB RAM - sufficient cache for ephemeral OS
  system_node_pool_min_count           = 5
  system_node_pool_max_count           = 7
  system_node_pool_enable_auto_scaling = true
  system_node_pool_os_disk_size        = 128
  system_node_pool_os_disk_type        = "Ephemeral"
  system_node_pool_zones               = ["1", "2", "3"]
  system_node_pool_labels = {
    "nodeType"  = "system"
    "lifecycle" = "OnDemand"
  }


  system_node_pool_taints    = []
  system_node_pool_max_surge = "10%"
  system_node_pool_max_pods  = 250 # Maximum pods per node in system pool
  # Optional: Custom temporary name for node pool rotation (defaults to "testtemp" if not provided)
  system_node_pool_temporary_name_for_rotation = "systemtemp"

  # User Node Pools Configuration
  user_node_pools = {
    "workerz1" = {
      vm_size              = "Standard_F8s_V2" # 8 vCPUs, 16 GB RAM - compute-optimized workload
      min_count            = 28
      max_count            = 30
      auto_scaling_enabled = true
      os_disk_size         = 100
      os_disk_type         = "Managed"
      zones                = ["1"]
      max_pods             = 250 # Maximum pods per node
      # Optional: Custom temporary name for node pool rotation (defaults to "workerz1temp" if not provided)
      temporary_name_for_rotation = "workerz1temp"
      labels = {
        "lifecycle"     = "OnDemand"
        "zone"          = "1"
        "workload-type" = "qa-uae"
      }
      taints = []
      tags   = {}
    }
    "workerz2" = {
      vm_size              = "Standard_F8s_V2" # 8 vCPUs, 64 GB RAM - memory-optimized workload
      min_count            = 28
      max_count            = 30
      auto_scaling_enabled = true
      os_disk_size         = 100
      os_disk_type         = "Managed"
      zones                = ["2"]
      max_pods             = 250 # Maximum pods per node
      # Optional: Custom temporary name for node pool rotation (defaults to "workerz2temp" if not provided)
      temporary_name_for_rotation = "workerz2temp"
      labels = {
        "lifecycle"     = "OnDemand"
        "zone"          = "2"
        "workload-type" = "qa-uae"
      }
      taints = []
      tags   = {}
    }
    "workerz3" = {
      vm_size              = "Standard_F8s_V2" # 8 vCPUs, 64 GB RAM - memory-optimized workload
      min_count            = 28
      max_count            = 30
      auto_scaling_enabled = true
      os_disk_size         = 100
      os_disk_type         = "Managed"
      zones                = ["3"]
      max_pods             = 250 # Maximum pods per node
      # Optional: Custom temporary name for node pool rotation (defaults to "workerz3temp" if not provided)
      temporary_name_for_rotation = "workerz3temp"
      labels = {
        "lifecycle"     = "OnDemand"
        "zone"          = "3"
        "workload-type" = "qa-uae"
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
  enable_azure_ad_integration = true

  # alef-qa-kubernetes group
  admin_group_object_ids = values(module.aks_azuread_groups.group_object_ids)
  enable_azure_rbac      = true
  enable_kubernetes_rbac = false
  # ACR Integration
  acr_id               = data.azurerm_container_registry.devops_acr.id
  assign_acr_pull_role = true
  # Add-ons Configuration
  azure_policy_enabled       = true
  oms_agent_enabled          = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_law.id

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
    "environment" = "qa"
    "managed-by"  = "terraform"
    "created-by"  = "aks-module"
    "project"     = "AlefEducation"
    "department"  = "engineering"
  }

  #depends_on = [module.aks_azuread_groups]

  # Tags (use Kubernetes-compliant labels)
  tags = local.tags

  # DNS zone virtual network links
  dns_link_vnet_ids = [
    data.azurerm_virtual_network.vnet-connectivity.id,
    data.azurerm_virtual_network.vnet-devops.id
  ]

  # Enable AKS Diagnostics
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

  # Enable Prometheus monitoring integration
  enable_prometheus_monitoring  = true
  enable_managed_prometheus_dce = false # Use existing DCE from DevOps, don't create new one
  azure_monitor_workspace_id    = data.azurerm_monitor_workspace.prometheus.id
  existing_dce_id               = data.azurerm_monitor_data_collection_endpoint.prometheus_dce.id
  grafana_principal_id          = data.azurerm_dashboard_grafana.grafana.identity[0].principal_id
  dcr_name_prefix               = "dcr"
  dcr_kind                      = "Linux"

  defender_log_analytics_workspace_id = data.azurerm_log_analytics_workspace.qa_law.id



  # Azure Monitor Metrics Configuration
  # Module automatically formats as: pods=[app,version,environment] (Azure required format)
  enable_monitor_metrics         = true
  monitor_metrics_labels_allowed = ["app", "version", "environment"]
}

#Azure AD group for the AKS Authentication

module "aks_azuread_groups" {
  source = "../../../../module/azure/azuread-groups"

  groups = {
    aks_admins = {
      display_name     = "AKS-Admin-INT-QA"
      description      = "Azure AD group for AKS cluster administrators"
      security_enabled = true
      mail_enabled     = false
      mail_nickname    = "AKS-Admin-INT-QA"
    }
  }
  group_members = {
    member1 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "f89ca4c2-d453-48a3-b6ef-cb1ac68d1104" #  Bony Object id
    },
    member2 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "8f6d8768-e3e1-439d-9df3-fa7929dcf6ee" # Deepanshu Object id
    },
    member3 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "97d9b3f8-e475-433c-bc87-ca4c1998f513" # Mohd Faiz Object id
    },
    member4 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "23358229-e111-466c-b32d-3419bd523742" # SP Atlantis
    },
    member5 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "df2eebc8-843b-4963-8193-2526f715de14" # Ramana Object ID
    },
    member6 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "5d04c8ae-4beb-40c3-a473-9d101b80bba8" # Latif Object ID
    },
    member7 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "9fd78da0-c5ce-44ec-bd2e-ba140c52a3c5" # Tech Azure Admin Object ID
    },
    member8 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "6fc9f0cf-e83f-4dda-9a6f-6e0e8453599b" # Swastik Object ID
    },
    member9 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "1340d78a-f39f-48ec-8918-d6acd33d96a9" # Omnia Object ID
    }
  }
}