# AKS Module Variables

# Basic Configuration
variable "cluster_name" {
  description = "Name of the AKS cluster"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Location for the AKS cluster"
  type        = string
  default     = "UAE North"
}

variable "dns_prefix" {
  description = "DNS prefix for the AKS cluster"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version for the AKS cluster"
  type        = string
  default     = "1.31.1"
}

variable "sku_tier" {
  description = "SKU tier for the AKS cluster"
  type        = string
  default     = "Premium"
  validation {
    condition     = contains(["Free", "Premium"], var.sku_tier)
    error_message = "SKU tier must be either 'Free' or 'Premium'."
  }
}

# Network Configuration
variable "virtual_network_name" {
  description = "Name of the virtual network"
  type        = string
}

variable "aks_subnet_name" {
  description = "Name of the AKS subnet"
  type        = string
  default     = "subnet-aks"
}

variable "system_subnet_name" {
  description = "Name of the system subnet"
  type        = string
  default     = "subnet-aks"
}

variable "network_plugin" {
  description = "Network plugin for AKS"
  type        = string
  default     = "azure"
  validation {
    condition     = contains(["azure", "kubenet"], var.network_plugin)
    error_message = "Network plugin must be either 'azure' or 'kubenet'."
  }
}

variable "network_policy" {
  description = "Network policy for AKS"
  type        = string
  default     = "azure"
  validation {
    condition     = contains(["azure", "calico"], var.network_policy)
    error_message = "Network policy must be either 'azure' or 'calico'."
  }
}

variable "network_plugin_mode" {
  description = "Network plugin mode for AKS"
  type        = string
  default     = "overlay"
  validation {
    condition     = contains(["overlay", "bridge"], var.network_plugin_mode)
    error_message = "Network plugin mode must be either 'overlay' or 'bridge'."
  }
}

variable "service_cidr" {
  description = "CIDR for Kubernetes services"
  type        = string
  default     = "10.205.6.0/24"
}

variable "dns_service_ip" {
  description = "IP address for DNS service"
  type        = string
  default     = "10.205.6.10"
}

variable "pod_cidr" {
  description = "CIDR for Kubernetes pods"
  type        = string
  default     = "10.205.5.0/24"
}

variable "load_balancer_sku" {
  description = "SKU for the load balancer"
  type        = string
  default     = "standard"
  validation {
    condition     = contains(["standard"], var.load_balancer_sku)
    error_message = "Load balancer SKU must be 'standard'."
  }
}

variable "outbound_type" {
  description = "The outbound (egress) routing method which should be used for this Kubernetes Cluster. Possible values are loadBalancer, userDefinedRouting, managedNATGateway and userAssignedNATGateway"
  type        = string
  default     = "loadBalancer"
  validation {
    condition     = contains(["loadBalancer", "userDefinedRouting", "managedNATGateway", "userAssignedNATGateway"], var.outbound_type)
    error_message = "Outbound type must be one of: loadBalancer, userDefinedRouting, managedNATGateway, userAssignedNATGateway."
  }
}

# variable "remove_external_load_balancer" {
#   description = "Remove the default external load balancer service to use only internal load balancer"
#   type        = bool
#   default     = false
# }

# Load Balancer Profile Configuration - Commented out to revert to original state
# variable "load_balancer_profile_enabled" {
#   description = "Enable load balancer profile configuration"
#   type        = bool
#   default     = false
# }

# variable "managed_outbound_ip_count" {
#   description = "Number of managed outbound IPs for load balancer"
#   type        = number
#   default     = 0
# }

# variable "outbound_ip_address_ids" {
#   description = "List of outbound IP address IDs for load balancer"
#   type        = list(string)
#   default     = []
# }

# variable "outbound_ports_allocated" {
#   description = "Number of outbound ports allocated for load balancer"
#   type        = number
#   default     = 0
# }

# Private Cluster Configuration
variable "private_cluster_enabled" {
  description = "Enable private cluster"
  type        = bool
  default     = true
}

variable "private_dns_zone_id" {
  description = "Private DNS zone ID for private cluster"
  type        = string
  default     = null
}

# System Node Pool Configuration
variable "system_node_pool_name" {
  description = "Name of the system node pool"
  type        = string
  default     = "system"
}

variable "system_node_pool_vm_size" {
  description = "VM size for system node pool"
  type        = string
  default     = "D4s_v3"
}

variable "system_node_pool_min_count" {
  description = "Minimum number of nodes in system pool"
  type        = number
  default     = 2
}

variable "system_node_pool_max_count" {
  description = "Maximum number of nodes in system pool"
  type        = number
  default     = 13
}

variable "system_node_pool_enable_auto_scaling" {
  description = "Enable cluster autoscaler for the system node pool"
  type        = bool
  default     = false
}

variable "system_node_pool_os_disk_size" {
  description = "OS disk size for system node pool"
  type        = number
  default     = 100
}

variable "system_node_pool_os_disk_type" {
  description = "OS disk type for system node pool"
  type        = string
  default     = "Ephemeral"
  validation {
    condition     = contains(["Ephemeral", "Managed"], var.system_node_pool_os_disk_type)
    error_message = "OS disk type must be either 'Ephemeral' or 'Managed'."
  }
}

variable "system_node_pool_zones" {
  description = "Availability zones for system node pool"
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "system_node_pool_labels" {
  description = "Labels for system node pool"
  type        = map(string)
  default = {
    "nodeType"  = "system"
    "lifecycle" = "OnDemand"
  }
}

variable "system_node_pool_taints" {
  description = "Taints for system node pool"
  type        = list(string)
  default     = []
}

variable "system_node_pool_max_surge" {
  description = "Maximum number of nodes that can be added during system node pool upgrade"
  type        = string
  default     = "10%"
}

variable "system_node_pool_drain_timeout_in_minutes" {
  description = "Drain timeout in minutes for system node pool upgrades"
  type        = number
  default     = 30
}

variable "system_node_pool_node_soak_duration_in_minutes" {
  description = "Node soak duration in minutes for system node pool upgrades"
  type        = number
  default     = 0
}

variable "system_node_pool_max_pods" {
  description = "Maximum number of pods that can run on each node in the system node pool. Optional - only set during node pool creation, cannot be updated later"
  type        = number
  default     = null
}

variable "system_node_pool_temporary_name_for_rotation" {
  description = "Temporary name for node pool rotation when updating system node pool properties. Optional - if not provided, defaults to '{system_node_pool_name}temp'. Only needed when updating certain properties on existing clusters."
  type        = string
  default     = null
}

variable "user_node_pool_max_surge" {
  description = "Maximum number of nodes that can be added during user node pool upgrade"
  type        = string
  default     = "10%"
}

variable "user_node_pool_drain_timeout_in_minutes" {
  description = "Drain timeout in minutes for user node pool upgrades"
  type        = number
  default     = 30
}

variable "user_node_pool_node_soak_duration_in_minutes" {
  description = "Node soak duration in minutes for user node pool upgrades"
  type        = number
  default     = 0
}

# User Node Pools Configuration
variable "user_node_pools" {
  description = "Configuration for user node pools"
  type = map(object({
    vm_size                     = string
    min_count                   = number
    max_count                   = number
    auto_scaling_enabled        = optional(bool, false)
    os_disk_size                = number
    os_disk_type                = string
    zones                       = list(string)
    labels                      = map(string)
    taints                      = list(string)
    tags                        = map(string)
    max_pods                    = optional(number, null)
    temporary_name_for_rotation = optional(string, null)
  }))
  default = {
    "nprd-k8-worker-1a" = {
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
    "nprd-k8-worker-1b" = {
      vm_size      = "D4s_v3"
      min_count    = 1
      max_count    = 10
      os_disk_size = 100
      os_disk_type = "Ephemeral"
      zones        = ["2"]
      labels = {
        "nodeType"  = "user"
        "lifecycle" = "OnDemand"
        "zone"      = "1b"
      }
      taints = []
      tags   = {}
    }
    "nprd-k8-worker-1c" = {
      vm_size      = "D4s_v3"
      min_count    = 1
      max_count    = 10
      os_disk_size = 100
      os_disk_type = "Ephemeral"
      zones        = ["3"]
      labels = {
        "nodeType"  = "user"
        "lifecycle" = "OnDemand"
        "zone"      = "1c"
      }
      taints = []
      tags   = {}
    }
  }
}

# RBAC Configuration
variable "rbac_enabled" {
  description = "Enable RBAC"
  type        = bool
  default     = false
}


# Azure AD variables removed - using local authentication only

variable "local_account_disabled" {
  description = "Disable local accounts for AKS cluster"
  type        = bool
  default     = false
}

# Add-ons Configuration
variable "azure_policy_enabled" {
  description = "Enable Azure Policy addon"
  type        = bool
  default     = true
}

variable "oms_agent_enabled" {
  description = "Enable OMS agent"
  type        = bool
  default     = true
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID"
  type        = string
  default     = null
}

# Auto-upgrade Configuration
variable "automatic_channel_upgrade" {
  description = "Automatic channel upgrade"
  type        = string
  default     = "stable"
  validation {
    condition     = contains(["none", "patch", "minor", "node-image", "rapid", "stable"], var.automatic_channel_upgrade)
    error_message = "Automatic channel upgrade must be one of: none, patch, minor, node-image, rapid, stable."
  }
}

variable "maintenance_window_day" {
  description = "Maintenance window day"
  type        = string
  default     = "Sunday"
}

variable "maintenance_window_hours" {
  description = "Maintenance window hours"
  type        = list(number)
  default     = [0]
}

# Node Security Configuration
variable "node_os_channel_upgrade" {
  description = "Node OS channel upgrade"
  type        = string
  default     = "NodeImage"
  validation {
    condition     = contains(["None", "Unmanaged", "SecurityPatch", "NodeImage"], var.node_os_channel_upgrade)
    error_message = "Node OS channel upgrade must be one of: None, Unmanaged, SecurityPatch, NodeImage."
  }
}

variable "node_os_upgrade_channel" {
  description = "Node OS upgrade channel"
  type        = string
  default     = "NodeImage"
  validation {
    condition     = contains(["None", "Unmanaged", "SecurityPatch", "NodeImage"], var.node_os_upgrade_channel)
    error_message = "Node OS upgrade channel must be one of: None, Unmanaged, SecurityPatch, NodeImage."
  }
}

# Workload Identity
variable "workload_identity_enabled" {
  description = "Enable workload identity"
  type        = bool
  default     = true
}

# Managed Identity
variable "identity_type" {
  description = "Type of identity for AKS cluster (SystemAssigned or UserAssigned)"
  type        = string
  default     = "UserAssigned"
  validation {
    condition     = contains(["SystemAssigned", "UserAssigned"], var.identity_type)
    error_message = "Identity type must be either 'SystemAssigned' or 'UserAssigned'."
  }
}

variable "create_managed_identity" {
  description = "Create a new managed identity for AKS (set to false if using existing identity)"
  type        = bool
  default     = true
}

variable "existing_managed_identity_id" {
  description = "ID of existing managed identity to use (when create_managed_identity is false)"
  type        = string
  default     = ""
}

# Blob Upload Managed Identity
variable "create_blob_upload_identity" {
  description = "Create a managed identity for blob upload operations (default: false to prevent drift in other AKS clusters)"
  type        = bool
  default     = false
}

variable "blob_upload_identity_name" {
  description = "Name of the blob upload managed identity (only used if create_blob_upload_identity is true)"
  type        = string
  default     = ""
}

variable "storage_account_id_for_blob_role" {
  description = "Storage account ID to assign Storage Blob Data Contributor role to blob upload identity (only used if create_blob_upload_identity is true)"
  type        = string
  default     = ""
}

# Blob Upload Federated Identity Credentials
variable "create_blob_upload_federated_credentials" {
  description = "Create federated identity credentials for blob upload identity (default: false)"
  type        = bool
  default     = false
}

variable "blob_upload_federated_credentials" {
  description = "Map of federated identity credentials for blob upload identity. Key is credential name, value contains namespace and service_account"
  type = map(object({
    namespace      = string
    service_account = string
  }))
  default = {}
}


variable "oidc_issuer_enabled" {
  description = "Enable OIDC issuer"
  type        = bool
  default     = true
}

# Virtual Node Pools
variable "enable_virtual_node_pools" {
  description = "Enable Virtual Node Pools (ACI Connector)"
  type        = bool
  default     = false
}

variable "aci_connector_subnet_name" {
  description = "Name of the subnet for ACI connector"
  type        = string
  default     = "subnet-aci"
}

# Key Vault Secrets Provider
variable "key_vault_secrets_provider_enabled" {
  description = "Enable Key Vault secrets provider"
  type        = bool
  default     = true
}

# Monitoring
variable "enable_monitor_metrics" {
  description = "Enable monitor metrics for Azure Managed Prometheus integration"
  type        = bool
  default     = true
}

variable "monitor_metrics_annotations_allowed" {
  description = "Allowed annotations for monitor metrics"
  type        = list(string)
  default     = null
}

variable "monitor_metrics_labels_allowed" {
  description = "Allowed labels for monitor metrics"
  type        = list(string)
  default     = null
}

variable "enable_azure_monitor_profile" {
  description = "Enable Azure Monitor profile for Managed Prometheus metrics collection"
  type        = bool
  default     = true
}

variable "enable_prometheus_recording_rules" {
  description = "Enable Prometheus recording rules for nodes, workloads, and containers visualizations"
  type        = bool
  default     = true
}

variable "enable_node_recording_rules" {
  description = "Enable Node recording rules (Linux nodes)"
  type        = bool
  default     = true
}

variable "enable_kubernetes_recording_rules" {
  description = "Enable Kubernetes recording rules for workloads and containers"
  type        = bool
  default     = true
}

variable "enable_windows_recording_rules" {
  description = "Enable Windows node and Kubernetes recording rules"
  type        = bool
  default     = false
}

variable "enable_windows_node_recording_rules" {
  description = "Enable Windows node recording rules"
  type        = bool
  default     = false
}

variable "enable_ux_recording_rules" {
  description = "Enable UX (User Experience) recording rules for enhanced visualizations"
  type        = bool
  default     = true
}

variable "enable_ux_windows_recording_rules" {
  description = "Enable UX recording rules for Windows nodes"
  type        = bool
  default     = false
}

variable "skip_existing_prometheus_rules" {
  description = "Skip creation of Prometheus rule groups if they already exist (set to true if you need to import existing resources)"
  type        = bool
  default     = false
}

# ACR Integration
variable "assign_acr_pull_role" {
  description = "Assign ACR pull role to AKS identity"
  type        = bool
  default     = true
}

variable "acr_id" {
  description = "ACR resource ID"
  type        = string
  default     = null
}

variable "admin_group_object_ids" {
  description = "List of Azure AD group object IDs for AKS admin access"
  type        = list(string)
  default     = []
}

variable "enable_aks_diagnostics" {
  description = "Enable diagnostic settings for AKS to Log Analytics"
  type        = bool
  default     = true
}

variable "enable_aks_metrics" {
  description = "Enable metrics collection for AKS diagnostics"
  type        = bool
  default     = true
}

variable "aks_diagnostic_log_categories" {
  description = "List of log categories to enable for AKS diagnostics"
  type        = list(string)
  default = [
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
}

# Team Namespaces Configuration
variable "create_team_namespaces" {
  description = "Enable creation of team namespaces"
  type        = bool
  default     = false
}

variable "team_namespaces" {
  description = "List of team namespaces to create"
  type        = list(string)
  default     = []
}

variable "namespace_labels" {
  description = "Labels to apply to team namespaces"
  type        = map(string)
  default     = {}
}

variable "namespace_annotations" {
  description = "Annotations to apply to team namespaces"
  type        = map(string)
  default     = {}
}

variable "default_namespace_labels" {
  description = "Default labels to apply to team namespaces (can be overridden by namespace_labels)"
  type        = map(string)
  default = {
    "environment" = "non-prod"
    "managed-by"  = "terraform"
    "created-by"  = "aks-module"
  }
}

variable "default_namespace_annotations" {
  description = "Default annotations to apply to team namespaces (can be overridden by namespace_annotations)"
  type        = map(string)
  default = {
    "created-at" = "dynamic"
  }
}

# Maintenance Configuration - handled via maintenance_window block in AKS cluster

# Tags
variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default = {
    Environment = "Non-Production"
    Purpose     = "AKS Cluster"
    Owner       = "DevOps Team"
    Build       = "IAC"
  }
}

# Enable Azure AD (Microsoft Entra) integration with AKS
variable "enable_azure_ad_integration" {
  description = "Set to true to enable Azure AD (Microsoft Entra) integration for AKS cluster."
  type        = bool
  default     = true
}

# Enable Azure RBAC for Kubernetes resources
variable "enable_azure_rbac" {
  description = "Set to true to enable Azure RBAC for Kubernetes resources in the AKS cluster."
  type        = bool
  default     = true
}
# Managed Prometheus and Grafana Integration
variable "enable_prometheus_monitoring" {
  description = "Enable Azure Managed Prometheus monitoring for AKS cluster"
  type        = bool
  default     = false
}

variable "azure_monitor_workspace_id" {
  description = "ID of the Azure Monitor workspace for Prometheus"
  type        = string
  default     = null
}

variable "grafana_principal_id" {
  description = "Managed Grafana workspace principal ID to grant Monitoring Data Reader"
  type        = string
  default     = null
}

variable "dcr_name_prefix" {
  description = "Prefix for the data collection rule name"
  type        = string
  default     = "dcr"
}

variable "dcr_kind" {
  description = "Kind for the Data Collection Rule (Linux or Windows)"
  type        = string
  default     = "Linux"
  validation {
    condition     = contains(["Linux", "Windows"], var.dcr_kind)
    error_message = "DCR kind must be either 'Linux' or 'Windows'."
  }
}

variable "enable_managed_prometheus_dce" {
  description = "Enable Data Collection Endpoint (DCE) for managed Prometheus"
  type        = bool
  default     = true
}

# Enable Kubernetes RBAC
variable "enable_kubernetes_rbac" {
  description = "Set to true to enable Kubernetes RBAC (Role-Based Access Control) on the AKS cluster."
  type        = bool
  default     = false
}

variable "existing_dce_id" {
  description = "ID of an existing Data Collection Endpoint to use instead of creating a new one"
  type        = string
  default     = null
}

variable "dce_name_prefix" {
  description = "Prefix for the Data Collection Endpoint name"
  type        = string
  default     = "dce"
}


# Frequency of maintenance window for control-plane auto-upgrades (e.g., "Weekly", "Daily", "AbsoluteMonthly", "RelativeMonthly")
variable "upgrade_frequency_cluster" {
  description = "Frequency of maintenance window for control-plane auto-upgrades."
  type        = string
  default     = "Weekly"
}

# Interval count for the maintenance window for the control-plane; e.g., every 1 week if frequency = "Weekly"
variable "upgrade_interval_cluster" {
  description = "Interval count for the control-plane maintenance window."
  type        = number
  default     = 1
}

# Day of week when the control-plane maintenance window starts (when frequency = "Weekly")
variable "upgrade_day_cluster" {
  description = "Day of week for control-plane maintenance window."
  type        = string
  default     = "Sunday"
}

# Start time of day (HH:mm) when the control-plane maintenance window begins
variable "upgrade_start_time_cluster" {
  description = "Start time of day for control-plane maintenance window."
  type        = string
  default     = "1:00"
}

# UTC offset (timezone) for the control-plane maintenance window (e.g., "+00:00", "+05:30")
variable "upgrade_utc_cluster" {
  description = "UTC offset for control-plane maintenance window."
  type        = string
  default     = "+04:00"
}

# Duration in hours of the control-plane maintenance window
variable "upgrade_duration_cluster" {
  description = "Duration in hours for control-plane maintenance window."
  type        = number
  default     = 4
}

# Start date (YYYY-MM-DD) when the control-plane maintenance window becomes active
variable "upgrade_start_date_cluster" {
  description = "Start date when the control-plane maintenance window becomes active."
  type        = string
  default     = null
}

# Frequency of maintenance window for node OS upgrades (e.g., "Daily", "Weekly", "AbsoluteMonthly")
variable "upgrade_frequency_nodes" {
  description = "Frequency of maintenance window for node OS upgrades."
  type        = string
  default     = "Weekly"
}

# Interval count for node OS maintenance window; e.g., every 1 day/week/month depending on frequency
variable "upgrade_interval_nodes" {
  description = "Interval count for node OS maintenance window."
  type        = number
  default     = 1
}

# Day of week when node OS maintenance window starts (applicable when frequency = "Weekly")
variable "upgrade_day_nodes" {
  description = "Day of week for node OS maintenance window."
  type        = string
  default     = "Sunday"
}

# Start time of day (HH:mm) when the node OS maintenance window begins
variable "upgrade_start_time_nodes" {
  description = "Start time of day for node OS maintenance window."
  type        = string
  default     = "02:00"
}

# UTC offset (timezone) for node OS maintenance window (e.g., "+00:00", "+05:30")
variable "upgrade_utc_nodes" {
  description = "UTC offset for node OS maintenance window."
  type        = string
  default     = "+04:00"
}

# Duration in hours of the node OS maintenance window
variable "upgrade_duration_nodes" {
  description = "Duration in hours for node OS maintenance window."
  type        = number
  default     = 6
}

# Start date (YYYY-MM-DD) when the node OS maintenance window becomes active
variable "upgrade_start_date_nodes" {
  description = "Start date when the node OS maintenance window becomes active."
  type        = string
  default     = null
}

variable "enable_cloudzero" {
  type    = bool
  default = false
}

variable "enable_datadog" {
  type    = bool
  default = false
}

variable "enable_external_dns" {
  type    = bool
  default = false
}

variable "enable_external_secret" {
  type    = bool
  default = false
}

variable "enable_fluxcd" {
  type    = bool
  default = false
}

variable "enable_gremlin" {
  type    = bool
  default = false
}

variable "enable_ingress_controller" {
  type    = bool
  default = false
}

variable "enable_karpenter" {
  type    = bool
  default = false
}

variable "enable_kyverno" {
  type    = bool
  default = false
}

variable "enable_kyverno_policies" {
  type    = bool
  default = false
}

variable "enable_notation_azure" {
  type    = bool
  default = false
}

variable "enable_linkerd" {
  type    = bool
  default = false
}

variable "enable_node_exporter" {
  type    = bool
  default = false
}

variable "enable_skooner" {
  type    = bool
  default = false
}

//

variable "subscription_id" {
  type = string
}
variable "cloudzero_values_file" {
  type    = string
  default = ""
}
variable "cloudzero_tags" {
  type    = map(string)
  default = {}
}
variable "datadog_values_file" {
  type    = string
  default = ""
}
variable "cloudzero_api_key" {
  type      = string
  default   = ""
  sensitive = true
}
variable "datadog_api_key" {
  type      = string
  default   = ""
  sensitive = true
}
variable "datadog_app_key" {
  type        = string
  default     = ""
  sensitive   = true
  description = "Optional Datadog APP key (required for Datadog APM or cluster agent features)"
}
variable "external_dns_values_file" {
  type    = string
  default = ""
}
variable "external_dns_tags" {
  description = "Tags to apply to external dns resources"
  type        = map(string)
  default     = {}
}
variable "external_secrets_values_file" {
  type    = string
  default = ""
}
variable "external_secrets_tags" {
  description = "Tags to apply to external secrets resources"
  type        = map(string)
  default     = {}
}
variable "github_known_host" {
  type    = string
  default = ""
}
variable "fluxcd_repositories" {
  description = "Map of repositories with path management configuration"
  type = map(object({
    gitrepo  = string
    branch   = string
    path     = string
    interval = optional(string, "1m")
    include = optional(list(object({
      fromPath        = string
      repository_name = string
      toPath          = string
    })), [])
    exclude = optional(string, "")
  }))
  default = {}
}
variable "flux_sync_base_gitrepo" {
  description = "Base Git repositories for FluxCD"
  type = list(object({
    name     = string
    gitrepo  = string
    branch   = string
    url      = string
    interval = string
  }))
  default = []
}
variable "namespace_repo_mapping" {
  description = "Map team namespaces to their repositories"
  type        = map(string)
  default     = {}
}
variable "fluxcd_team_namespaces" {
  description = "Team namespaces created by AKS module"
  type        = map(any)
  default     = {}
}
variable "fluxcd_namespace" {
  description = "Namespaces to ensure exist in the cluster"
  type        = set(string)
  default     = []
}
variable "kustomization_config" {
  description = "Kustomization configuration"
  type = object({
    timeout        = string
    retry_interval = string
    prune          = bool
    wait           = bool
    force          = bool
  })
  default = {
    timeout        = "5m"
    retry_interval = "30s"
    prune          = true
    wait           = true
    force          = false
  }
}
variable "fluxcd_tags" {
  description = "Tags to apply to FluxCD resources"
  type        = map(string)
  default     = {}
}
variable "gremlin_values_file" {
  description = "path to the value file"
  type        = string
  default     = ""
}
variable "gremlin_team_secret" {
  type        = string
  default     = ""
  sensitive   = true
  description = "Gremlin team secret value (from Key Vault or provided directly)"
}
variable "ingress_controller_manifest_file" {
  description = "path to the manifest file"
  type        = string
  default     = ""
}
variable "linkerd_values_file" {
  description = "path to the value file"
  type        = string
  default     = ""
}
variable "kyverno_values_file" {
  description = "path to the value file"
  type        = string
  default     = ""
}
variable "kyverno_policies_values_file" {
  description = "path to the value file"
  type        = string
  default     = ""
}
variable "kyverno_allowed_registries" {
  description = "List of allowed registries for Kyverno Notation Azure"
  type        = list(string)
  default = [
    "mcr.microsoft.com",
    "docker.io",
    "ghcr.io",
    "quay.io"
  ]
}
variable "kyverno_namespace_ignored" {
  description = "List of namespaces to ignore for Kyverno Notation Azure"
  type        = list(string)
  default = [
    "kube-system",
    "kube-public",
    "kube-node-lease",
    "kyverno",
    "flux-system",
    "external-secrets"
  ]
}
variable "kyverno_acr_endpoint" {
  description = "ACR endpoint for Kyverno Notation Azure"
  type        = string
  default     = ""
}
variable "kyverno_azure_workload_identity_client_id" {
  type    = string
  default = ""
}
variable "kyverno_azure_signer_id" {
  type    = string
  default = ""
}
variable "kyverno_tags" {
  description = "Tags to apply to kyverno resources"
  type        = map(string)
  default     = {}
}
variable "skooner_values_file" {
  description = "path to the value file"
  type        = string
  default     = ""
}
variable "skooner_tags" {
  description = "Tags to apply to skooner resources"
  type        = map(string)
  default     = {}
}
variable "node_exporter_enable_service_monitor" {
  description = "Set to true if using kube-prometheus-stack"
  type        = bool
  default     = false
}
variable "node_exporter_values_file" {
  description = "path to the value file"
  type        = string
  default     = ""
}
variable "node_exporter_tags" {
  description = "Tags to apply to node exporter resources"
  type        = map(string)
  default     = {}
}
variable "karpenter_nodepool_configs" {
  description = "Map of NodePool configurations"
  type = map(object({
    name          = string
    description   = string
    cpu_limit     = string
    memory_limit  = string
    capacity_type = string
    sku_cpu       = list(string)
    sku_family    = list(string)
    labels        = map(string)
  }))
  default = {
    default = {
      name          = "default"
      description   = "General purpose NodePool for generic workloads"
      cpu_limit     = "50000"
      memory_limit  = "50000Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["D"]
      labels = {
        Name = "karpenter-default"
      }
    }
    nprde2espot = {
      name          = "nprde2espot"
      description   = "E2E testing NodePool with spot instances"
      cpu_limit     = "10000"
      memory_limit  = "10000Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["D", "E"]
      labels = {
        Name        = "karpenter-nprde2espot"
        Environment = "e2e"
        Workload    = "testing"
      }
    }
    nprdjackalsspot = {
      name          = "nprdjackalsspot"
      description   = "jackals testing NodePool with spot instances"
      cpu_limit     = "10000"
      memory_limit  = "10000Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["D", "E"]
      labels = {
        Name          = "karpenter-nprdjackalsspot"
        Environment   = "jackals"
        Workload      = "testing"
        workload-type = "jackals"
      }
    }
    nprdpreprodspot = {
      name          = "nprdpreprodspot"
      description   = "Preprod  NodePool with spot instances"
      cpu_limit     = "10000"
      memory_limit  = "10000Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["D", "E"]
      labels = {
        Name          = "karpenter-nprdpreprodspot"
        Environment   = "preprod"
        Workload      = "testing"
        workload-type = "preprod"
      }
    }
    nprdrcspot = {
      name          = "nprdrcspot"
      description   = "Resource constrained NodePool with spot instances"
      cpu_limit     = "20000"
      memory_limit  = "20000Gi"
      capacity_type = "spot"
      sku_cpu       = ["4", "8", "16"]
      sku_family    = ["F"]
      labels = {
        Name        = "karpenter-nprdrcspot"
        Environment = "resource-constrained"
        Workload    = "compute-intensive"
      }
    }
    nprdcclrcspot = {
      name          = "nprdcclrcspot"
      description   = "Compute cluster NodePool with spot instances"
      cpu_limit     = "30000"
      memory_limit  = "30000Gi"
      capacity_type = "spot"
      sku_cpu       = ["8", "16", "32"]
      sku_family    = ["NC"]
      labels = {
        Name        = "karpenter-nprdcclrcspot"
        Environment = "compute-cluster"
        Workload    = "high-performance"
      }
    }
    nprdccle2espot = {
      name          = "nprdccle2espot"
      description   = "Compute cluster E2E testing NodePool with spot instances"
      cpu_limit     = "15000"
      memory_limit  = "15000Gi"
      capacity_type = "spot"
      sku_cpu       = ["2", "4", "8"]
      sku_family    = ["D", "E"]
      labels = {
        Name        = "karpenter-nprdccle2espot"
        Environment = "compute-cluster-e2e"
        Workload    = "testing-high-performance"
      }
    }
  }
}
variable "karpenter_nodeclass_file" {
  description = "path to the value file"
  type        = string
  default     = ""
}
variable "karpenter_create_nodeclass" {
  type    = bool
  default = false
}
variable "karpenter_tags" {
  description = "Tags to apply to karpenter resources"
  type        = map(string)
  default     = {}
}
variable "enable_kube_state_metrics" {
  type        = bool
  default     = false
  description = "do you want to install the heml release for kube state metrics"
}

variable "kube_state_metrics_helm_release_name" {
  type        = string
  default     = "kube-state-metrics"
  description = "name of the helm release for kube state metrics"
}

variable "kube_state_metrics_namespace_name" {
  type        = string
  default     = "kube-system"
  description = "namespace name of kube state metrics"
}

variable "kube_state_metrics_chart_version" {
  type        = string
  default     = "5.16.0"
  description = "version of the kube state metrics helm chart"
}
variable "kube_state_metrics_chart_repository" {
  type        = string
  default     = "https://prometheus-community.github.io/helm-charts"
  description = "helm chart repository for kube state metrics"
}

variable "kube_state_metrics_chart_name" {
  type        = string
  default     = "kube-state-metrics"
  description = "chart name of the kube state metrics"
}

variable "enable_sealed_secrets" {
  type        = bool
  default     = false
  description = "do you want to install the heml release for sealed secrets"
}

variable "sealed_secrets_helm_release_name" {
  type        = string
  default     = "sealed-secrets"
  description = "name of the helm release for sealed secrets"
}

variable "sealed_secrets_namespace_name" {
  type        = string
  default     = "kube-system"
  description = "namespace name of sealed secrets"
}

variable "sealed_secrets_chart_version" {
  type        = string
  default     = "2.15.0"
  description = "version of the sealed secrets helm chart"
}
variable "sealed_secrets_chart_repository" {
  type        = string
  default     = "https://bitnami-labs.github.io/sealed-secrets"
  description = "helm chart repository for sealed secrets"
}

variable "sealed_secrets_chart_name" {
  type        = string
  default     = "sealed-secrets"
  description = "chart name of the sealed secrets"
}

# Load Balancer and VMSS Configuration for Alerts
variable "lb_id" {
  description = "Load balancer ID for alerts (optional, will use data source if not provided)"
  type        = string
  default     = ""
}

variable "lb_name" {
  description = "Load balancer name for alerts (optional, will use data source if not provided)"
  type        = string
  default     = ""
}

variable "vmss_id" {
  description = "VMSS ID for alerts (optional, will use data source if not provided)"
  type        = string
  default     = ""
}

variable "vmss_name" {
  description = "VMSS name for alerts (optional, will use data source if not provided)"
  type        = string
  default     = ""
}

# Alert Configuration
variable "enable_alerts" {
  description = "Enable monitoring alerts for AKS"
  type        = bool
  default     = false
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for AKS alerts"
  type = object({
    api_server_down = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    cluster_unhealthy = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    node_cpu_pressure = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    node_memory_pressure = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    node_disk_pressure = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    node_not_ready = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    pod_crash_loop = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    pod_pending = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    container_restarts = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    autoscaler_issues = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    lb_health_probe_failed = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    lb_data_path_availability = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    lb_snat_port_exhaustion = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    lb_snat_ports_high = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    vmss_cpu_critical = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    vmss_memory_critical = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
  })
  default = {}
}

variable "dns_link_vnet_ids" {
  type = list(string)
}

variable "create_custom_namespaces" {
  type        = bool
  default     = false
  description = "do you want to create custom namespaces"
}

variable "managed_namespaces" {
  type        = list(string)
  default     = []
  description = "list of the namespaces that are required to be created"
}

variable "ingress_helm_release_name" {
  description = "Helm release name for the ingress controller"
  type        = string
  default     = "ingress-nginx"
}

variable "ingress_helm_repository" {
  description = "Helm chart repository URL"
  type        = string
  default     = "https://kubernetes.github.io/ingress-nginx"
}

variable "ingress_helm_chart" {
  description = "Helm chart name"
  type        = string
  default     = "ingress-nginx"
}

variable "ingress_helm_version" {
  description = "Optional Helm chart version"
  type        = string
  default     = ""
}

variable "ingress_helm_values_file" {
  description = "Path to a YAML values file to pass to the Helm release (optional)"
  type        = string
  default     = ""
}

variable "ingress_service_account_name" {
  description = "Service account name used by the ingress controller (for RBAC binding). If empty, the chart default will be used."
  type        = string
  default     = ""
}

variable "ingress_grant_cluster_admin" {
  description = "If true, create a ClusterRoleBinding granting cluster-admin to the ingress service account"
  type        = bool
  default     = false
}

variable "ingress_namespace" {
  description = "Kubernetes namespace to install the ingress controller into"
  type        = string
  default     = "ingress-nginx"
}

variable "enable_soda" {
  type        = bool
  default     = false
  description = "do you want to isntall soda"
}

variable "soda_helm_release_name" {
  type        = string
  default     = "soda-agent"
  description = "name for the soda helm release"
}

variable "soda_helm_repository" {
  type        = string
  default     = "https://helm.soda.io/soda-agent/"
  description = "url to the helm link repo"
}

variable "soda_namespace" {
  type        = string
  default     = "soda"
  description = "namespace for the soda helm release"
}

variable "soda_chart_name" {
  type        = string
  default     = "soda-agent"
  description = "name for the soda helm chart"
}

variable "soda_values_file" {
  type        = string
  default     = ""
  description = "path to the values file for the soda helm chart"
}

variable "soda_api_key_id_secret_name" {
  type        = string
  default     = "soda-api-key-id"
  description = "name of the secret in Key Vault for the soda API key ID"
}

variable "soda_api_key_secret_secret_name" {
  type        = string
  default     = "soda-api-key-secret"
  description = "name of the secret in Key Vault for the soda API key secret"
}

variable "defender_log_analytics_workspace_id" {
  description = "defedner log analytics workspace id"
  type        = string
  default     = ""
}

variable "system_node_pool_orchestration_version" {
  description = "Kubernetes version for system node pool. If null, uses cluster kubernetes_version"
  type        = string
  default     = null
}

variable "user_node_pool_orchestration_version" {
  description = "Kubernetes version for user node pools. If null, uses cluster kubernetes_version"
  type        = string
  default     = null
}

variable "enable_upgrade_override" {
  description = "Enable the upgrade_override block for AKS"
  type        = bool
  default     = false
}
 
variable "force_upgrade_enabled" {
  description = "Forces AKS upgrade even if it may cause disruption"
  type        = bool
  default     = false
}