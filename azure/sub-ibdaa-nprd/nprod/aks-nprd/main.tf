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
    "app.kubernetes.io/name"       = "ibdaa-aks-nprd-01"
    "app.kubernetes.io/instance"   = "ibdaa-aks-nprd-01"
    "app.kubernetes.io/version"    = "1.33.5"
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
  source          = "../../../../module/azure/aks"
  subscription_id = "eaa32c54-9bc8-47ec-86ae-f402aa934494"
  # Basic Configuration
  cluster_name        = "ibdaa-aks-nprd"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-nprod.name
  location            = data.azurerm_resource_group.rg-ibdaa-nprod.location
  dns_prefix          = "ibdaa-aks-nprd-01"
  kubernetes_version  = "1.33.5"
  sku_tier            = "Premium"

  # Managed Identity Configuration
  create_managed_identity      = false
  identity_type                = "UserAssigned"
  existing_managed_identity_id = data.azurerm_user_assigned_identity.ibdaa_aks_nprd_01_mi.id
  # Network Configuration
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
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

  dns_link_vnet_ids = [data.azurerm_virtual_network.vnet-devops.id, data.azurerm_virtual_network.nprd_vnet.id]

  # System Node Pool Configuration
  system_node_pool_name         = "syspool"
  system_node_pool_vm_size      = "Standard_D2s_v5" # 2 vCPUs, 8 GB RAM - sufficient cache for ephemeral OS
  system_node_pool_min_count    = 1
  system_node_pool_max_count    = 1
  system_node_pool_os_disk_size = 100
  system_node_pool_os_disk_type = "Managed"
  system_node_pool_zones        = ["1"]
  system_node_pool_labels = {
    "nodeType"  = "system"
    "lifecycle" = "OnDemand"
  }
  system_node_pool_taints    = []
  system_node_pool_max_surge = "10%"
  system_node_pool_temporary_name_for_rotation = "syspooltmp"

  # User Node Pools Configuration
  user_node_pools = {
    "workerz1" = {
      vm_size      = "Standard_D2s_v5" # 2 vCPUs, 8 GB RAM - compute-optimized workload
      min_count    = 1
      max_count    = 1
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
      temporary_name_for_rotation = "wrkrz1tmp"
      taints = []
      tags   = {}
    }
    "workerz2" = {
      vm_size      = "Standard_D2s_v5" # 2 vCPUs, 8 GB RAM - compute-optimized workload
      min_count    = 1
      max_count    = 1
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
      temporary_name_for_rotation = "wrkrz2tmp"
      taints = []
      tags   = {}
    }
    "workerz3" = {
      vm_size      = "Standard_D2s_v5" # 2 vCPUs, 8 GB RAM - compute-optimized workload
      min_count    = 1
      max_count    = 1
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
      temporary_name_for_rotation = "wrkrz3tmp"
      taints = []
      tags   = {}
    }
  }

  # Node Pool Upgrade Settings
  user_node_pool_max_surge = "10%"
  force_upgrade_enabled = false
  enable_upgrade_override = false

  # RBAC Configuration - Microsoft Entra ID with Kubernetes RBAC
  rbac_enabled           = true
  local_account_disabled = false # Disable local accounts - use Microsoft Entra ID only

  # Azure AD Integration Configuration (Robust Control)
  enable_azure_ad_integration = true
  admin_group_object_ids      = values(module.aks_azuread_groups.group_object_ids) //[] # alef-nprd-kubernetes group//["3409f83e-08df-45cd-83d7-ba8b9fe9ccb0"] # alef-nprd-kubernetes group
  enable_azure_rbac           = true
  enable_kubernetes_rbac      = false

  # ACR Integration
  acr_id               = data.azurerm_container_registry.nprd_acr.id
  assign_acr_pull_role = true

  # Add-ons Configuration
  azure_policy_enabled       = true
  oms_agent_enabled          = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.nprd_law.id
  defender_log_analytics_workspace_id = data.azurerm_log_analytics_workspace.law_ibdaa_nprd.id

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
    "environment" = "ibdaa-non-prod"
    "managed-by"  = "terraform"
    "created-by"  = "aks-module"
    "project"     = "AlefEducation"
    "department"  = "engineering"
  }

  # Tags (use Kubernetes-compliant labels)
  tags = local.tags



  # Enable AKS Diagnostics
  enable_aks_diagnostics = true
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
  depends_on                   = [module.aks_azuread_groups]

  # Enable Karpenter
  # enable_karpenter = false

  # #enable skooner
  # enable_skooner      = true
  # skooner_values_file = "${path.module}/plugins/skooner-values.yaml"
  # skooner_tags = {
  #   "Environment" = "nprod"
  #   "Project"     = "AlefEducation"
  #   "ManagedBy"   = "terraform"
  #   "CreatedBy"   = "aks-module"
  #   "Purpose"     = "kubernetes-dashboard"
  #   "Component"   = "skooner"
  #   "Owner"       = "devops-team"
  # }

  # enable_ingress_controller = true
  # ingress_helm_values_file  = "${path.module}/plugins/ingress-values.yaml"

  # enable_kube_state_metrics = true
  # enable_sealed_secrets     = true

  # enable_node_exporter     = true
  # create_custom_namespaces = true
  # managed_namespaces       = local.managed_namespaces
  # # enable_datadog  = true
  # # datadog_api_key = data.azurerm_key_vault_secret.datadog_api_key.value
  # # //datadog_app_key     = data.azurerm_key_vault_secret.datadog_app_key.value
  # # datadog_values_file = "${path.module}/plugins/datadog-values.yaml"

  # # enable_cloudzero      = true
  # # cloudzero_values_file = "${path.module}/plugins/cloudzero-values.yaml"
  # # cloudzero_api_key     = data.azurerm_key_vault_secret.cloudzero_api_key.value

  # Alert Configuration
  enable_alerts = false
  # action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  # alerts = {
  #   api_server_down = {
  #     enabled   = true
  #     threshold = 0.5
  #     severity  = 0
  #   }

  #   cluster_unhealthy = {
  #     enabled   = true
  #     threshold = 1
  #     severity  = 0
  #   }

  #   node_cpu_pressure = {
  #     enabled   = true
  #     threshold = 80
  #     severity  = 2
  #   }

  #   node_memory_pressure = {
  #     enabled   = true
  #     threshold = 85
  #     severity  = 2
  #   }

  #   node_disk_pressure = {
  #     enabled   = true
  #     threshold = 85
  #     severity  = 2
  #   }

  #   node_not_ready = {
  #     enabled   = true
  #     threshold = 10
  #     severity  = 1
  #   }

  #   # Load Balancer Alerts
  #   lb_health_probe_failed = {
  #     enabled   = true
  #     threshold = 50
  #     severity  = 0
  #   }

  #   lb_data_path_availability = {
  #     enabled   = true
  #     threshold = 99
  #     severity  = 0
  #   }

  #   lb_snat_port_exhaustion = {
  #     enabled   = true
  #     threshold = 90
  #     severity  = 0
  #   }

  #   lb_snat_ports_high = {
  #     enabled   = true
  #     threshold = 80
  #     severity  = 2
  #   }

  #   # VMSS Alerts
  #   vmss_cpu_critical = {
  #     enabled   = true
  #     threshold = 85
  #     severity  = 0
  #   }

  #   vmss_memory_critical = {
  #     enabled   = true
  #     threshold = 15
  #     severity  = 0
  #   }
  # }
}

module "aks_azuread_groups" {
  source = "../../../../module/azure/azuread-groups"

  groups = {
    aks_admins = {
      display_name     = "AKS-Admin-IBDAA-NPRD"
      description      = "Azure AD group for AKS cluster administrators"
      security_enabled = true
      mail_enabled     = false
      mail_nickname    = "AKS-Admin-IBDAA-NPRD"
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
      member_object_id = "9ea9ed26-286c-4905-8bd6-8d205412b3b8" # Rajat Object id
    },
    member4 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "97d9b3f8-e475-433c-bc87-ca4c1998f513" # Mohd Faiz Object id
    },
    member5 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "23358229-e111-466c-b32d-3419bd523742" # SP Atlantis
    },

    member6 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "df2eebc8-843b-4963-8193-2526f715de14" # Ramana Object ID
    },
    member7 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "5d04c8ae-4beb-40c3-a473-9d101b80bba8" # Latif Object ID
    },
    member8 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "9fd78da0-c5ce-44ec-bd2e-ba140c52a3c5" # Tech Azure Admin Object ID
    },
    member9 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "6fc9f0cf-e83f-4dda-9a6f-6e0e8453599b" # Swastik Object ID
    },
    member10 = {
      group_key        = "aks_admins"                           # matches the key in groups{}
      member_object_id = "1340d78a-f39f-48ec-8918-d6acd33d96a9" # Omnia Object ID
    }
  }
}
