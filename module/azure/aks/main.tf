# AKS Cluster Module
# Creates Azure Kubernetes Service cluster with comprehensive configuration
locals {
  today_date_cluster           = formatdate("YYYY-MM-DD", timestamp())
  effective_start_date_cluster = var.upgrade_start_date_cluster != "" ? var.upgrade_start_date_cluster : local.today_date_cluster
}
# Data sources
data "azurerm_resource_group" "main" {
  name = var.resource_group_name
}

data "azurerm_virtual_network" "main" {
  name                = var.virtual_network_name
  resource_group_name = var.resource_group_name
}

data "azurerm_subnet" "aks_subnet" {
  name                 = var.aks_subnet_name
  virtual_network_name = data.azurerm_virtual_network.main.name
  resource_group_name  = var.resource_group_name
}

data "azurerm_subnet" "system_subnet" {
  name                 = var.system_subnet_name
  virtual_network_name = data.azurerm_virtual_network.main.name
  resource_group_name  = var.resource_group_name
}

# User Assigned Identity for AKS (conditional creation)
resource "azurerm_user_assigned_identity" "aks_identity" {
  count = var.create_managed_identity ? 1 : 0

  name                = "${var.cluster_name}-aks-identity"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = data.azurerm_resource_group.main.location

  tags = merge(var.tags, { Created = formatdate("YYYY-MM-DD", timestamp()) })
  lifecycle {
    ignore_changes = [
      tags
    ]
  }
}

# Data source for existing managed identity
data "azurerm_user_assigned_identity" "existing_identity" {
  count = var.create_managed_identity ? 0 : 1

  name                = split("/", var.existing_managed_identity_id)[8]
  resource_group_name = split("/", var.existing_managed_identity_id)[4]
}

# Local value to get the correct identity ID
locals {
  managed_identity_id = var.identity_type == "UserAssigned" ? (
    var.create_managed_identity ? azurerm_user_assigned_identity.aks_identity[0].id : data.azurerm_user_assigned_identity.existing_identity[0].id
  ) : null

  managed_identity_principal_id = var.identity_type == "UserAssigned" ? (
    var.create_managed_identity ? azurerm_user_assigned_identity.aks_identity[0].principal_id : data.azurerm_user_assigned_identity.existing_identity[0].principal_id
  ) : azurerm_kubernetes_cluster.main.identity[0].principal_id

  # Data Collection Endpoint ID - use existing if provided, otherwise use created one
  dce_id = var.existing_dce_id != null ? var.existing_dce_id : (
    var.enable_managed_prometheus_dce && var.existing_dce_id == null ? azurerm_monitor_data_collection_endpoint.prometheus_dce[0].id : null
  )
}

# AKS Cluster
resource "azurerm_kubernetes_cluster" "main" {
  name                = var.cluster_name
  location            = data.azurerm_resource_group.main.location
  resource_group_name = data.azurerm_resource_group.main.name
  dns_prefix          = var.dns_prefix
  kubernetes_version  = var.kubernetes_version
  sku_tier            = var.sku_tier


  # Private cluster configuration
  private_cluster_enabled = var.private_cluster_enabled
  private_dns_zone_id     = var.private_dns_zone_id

  # Network configuration
  network_profile {
    network_plugin      = var.network_plugin
    network_plugin_mode = var.network_plugin_mode
    network_policy      = var.network_policy
    service_cidr        = var.service_cidr
    dns_service_ip      = var.dns_service_ip
    pod_cidr            = var.pod_cidr
    load_balancer_sku   = var.load_balancer_sku
    outbound_type       = var.outbound_type
  }

  #upgrade override
  dynamic "upgrade_override" {
  for_each = var.enable_upgrade_override ? [1] : []
  content {
    force_upgrade_enabled = var.force_upgrade_enabled
  }
  }

  # Default node pool (system)
  default_node_pool {
    name                        = var.system_node_pool_name
    vm_size                     = var.system_node_pool_vm_size
    node_count                  = var.system_node_pool_enable_auto_scaling ? null : var.system_node_pool_min_count
    vnet_subnet_id              = data.azurerm_subnet.system_subnet.id
    os_disk_size_gb             = var.system_node_pool_os_disk_size
    os_disk_type                = var.system_node_pool_os_disk_type
    type                        = "VirtualMachineScaleSets"
    zones                       = var.system_node_pool_zones
    auto_scaling_enabled        = var.system_node_pool_enable_auto_scaling
    min_count                   = var.system_node_pool_enable_auto_scaling ? var.system_node_pool_min_count : null
    max_count                   = var.system_node_pool_enable_auto_scaling ? var.system_node_pool_max_count : null
    max_pods                    = var.system_node_pool_max_pods
    temporary_name_for_rotation = var.system_node_pool_temporary_name_for_rotation != null ? var.system_node_pool_temporary_name_for_rotation : "${var.system_node_pool_name}temp"
    # Use explicit node pool version if provided, otherwise use cluster version
    orchestrator_version        = var.system_node_pool_orchestration_version != null ? var.system_node_pool_orchestration_version : var.kubernetes_version
    # Node labels
    node_labels = var.system_node_pool_labels

    # Upgrade settings
    upgrade_settings {
      max_surge                     = var.system_node_pool_max_surge
      drain_timeout_in_minutes      = var.system_node_pool_drain_timeout_in_minutes
      node_soak_duration_in_minutes = var.system_node_pool_node_soak_duration_in_minutes
    }
  }

  # Identity configuration
  identity {
    type         = var.identity_type
    identity_ids = var.identity_type == "UserAssigned" ? [local.managed_identity_id] : null
  }

  # RBAC configuration
  role_based_access_control_enabled = var.rbac_enabled

  # Azure AD integration - Microsoft Entra ID with Kubernetes RBAC

  # dynamic "azure_active_directory_role_based_access_control" {
  #   for_each = var.enable_azure_ad_integration && length(var.admin_group_object_ids) > 0 ? [1] : []
  #   content {
  #     admin_group_object_ids = var.admin_group_object_ids
  #   }
  # }
  dynamic "azure_active_directory_role_based_access_control" {
    for_each = var.enable_azure_ad_integration ? [1] : []
    content {
      admin_group_object_ids = length(var.admin_group_object_ids) > 0 ? var.admin_group_object_ids : null
      azure_rbac_enabled     = var.enable_azure_rbac
    }
  }

  local_account_disabled = var.local_account_disabled

  # Add-ons
  azure_policy_enabled = var.azure_policy_enabled

  # Automatic upgrade configuration
  automatic_upgrade_channel = var.automatic_channel_upgrade != "none" ? var.automatic_channel_upgrade : null

  # Maintenance window configuration (matches Azure portal settings)
  maintenance_window {
    allowed {
      day   = var.maintenance_window_day
      hours = var.maintenance_window_hours
    }
  }
  # Maintenance window configuration for the control plane autoupdates
  maintenance_window_auto_upgrade {
    frequency   = var.upgrade_frequency_cluster
    interval    = var.upgrade_interval_cluster
    day_of_week = var.upgrade_day_cluster
    start_time  = var.upgrade_start_time_cluster
    utc_offset  = var.upgrade_utc_cluster
    duration    = var.upgrade_duration_cluster
    start_date  = local.effective_start_date_cluster
  }

  # Maintenance window configuration for the node os
  maintenance_window_node_os {
    frequency   = var.upgrade_frequency_nodes
    interval    = var.upgrade_interval_nodes
    day_of_week = var.upgrade_day_nodes
    start_time  = var.upgrade_start_time_nodes
    utc_offset  = var.upgrade_utc_nodes
    duration    = var.upgrade_duration_nodes
    start_date  = local.effective_start_date_cluster
  }


  # Workload identity
  workload_identity_enabled = var.workload_identity_enabled
  oidc_issuer_enabled       = var.oidc_issuer_enabled

  # Key vault secrets provider
  key_vault_secrets_provider {
    secret_rotation_enabled = var.key_vault_secrets_provider_enabled
  }

  # Virtual Node Pools (ACI)
  dynamic "aci_connector_linux" {
    for_each = var.enable_virtual_node_pools ? [1] : []
    content {
      subnet_name = var.aci_connector_subnet_name
    }
  }
  microsoft_defender {
    log_analytics_workspace_id = var.defender_log_analytics_workspace_id
  }

  # Azure Monitor Prometheus integration
  # Accepts list format: ["app", "version", "environment"] and converts to comma-separated string
  dynamic "monitor_metrics" {
    for_each = var.enable_monitor_metrics ? [1] : []
    content {
      annotations_allowed = var.monitor_metrics_annotations_allowed != null ? "pods=[${join(",", var.monitor_metrics_annotations_allowed)}]" : "pods=[prometheus.io/scrape,prometheus.io/path,prometheus.io/port]"
      # Azure requires resource-specific format: pods=[app,version,environment]
      labels_allowed = var.monitor_metrics_labels_allowed != null ? "pods=[${join(",", var.monitor_metrics_labels_allowed)}]" : "pods=[app,version,environment]"
    }
  }

  tags = merge(var.tags, { Created = formatdate("YYYY-MM-DD", timestamp()) })
  lifecycle {
    ignore_changes = [

      azure_active_directory_role_based_access_control,
      workload_autoscaler_profile,
      tags
    ]
  }

  depends_on = [
    azurerm_user_assigned_identity.aks_identity,
    data.azurerm_user_assigned_identity.existing_identity
  ]
}

# User node pools
resource "azurerm_kubernetes_cluster_node_pool" "user_pools" {
  for_each = var.user_node_pools

  name                        = each.key
  kubernetes_cluster_id       = azurerm_kubernetes_cluster.main.id
  vm_size                     = each.value.vm_size
  node_count                  = try(each.value.auto_scaling_enabled, false) ? null : each.value.min_count
  auto_scaling_enabled        = try(each.value.auto_scaling_enabled, false)
  min_count                   = try(each.value.auto_scaling_enabled, false) ? each.value.min_count : null
  max_count                   = try(each.value.auto_scaling_enabled, false) ? each.value.max_count : null
  vnet_subnet_id              = data.azurerm_subnet.aks_subnet.id
  os_disk_size_gb             = each.value.os_disk_size
  os_disk_type                = each.value.os_disk_type
  zones                       = each.value.zones
  node_labels                 = each.value.labels
  node_taints                 = each.value.taints
  max_pods                    = try(each.value.max_pods, null)
  temporary_name_for_rotation = try(each.value.temporary_name_for_rotation, null) != null ? each.value.temporary_name_for_rotation : "${each.key}temp"
  # Use explicit node pool version if provided, otherwise use cluster version
  orchestrator_version        = var.user_node_pool_orchestration_version != null ? var.user_node_pool_orchestration_version : var.kubernetes_version
 
  # Upgrade settings
  upgrade_settings {
    max_surge                     = var.user_node_pool_max_surge
    drain_timeout_in_minutes      = var.user_node_pool_drain_timeout_in_minutes
    node_soak_duration_in_minutes = var.user_node_pool_node_soak_duration_in_minutes
  }
}

# Role assignments for AKS identity
resource "azurerm_role_assignment" "aks_identity_acr_pull" {
  count = var.assign_acr_pull_role ? 1 : 0

  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = local.managed_identity_principal_id
}

resource "azurerm_role_assignment" "aks_identity_network_contributor" {
  count = var.identity_type == "UserAssigned" && var.create_managed_identity ? 1 : 0

  scope                = data.azurerm_virtual_network.main.id
  role_definition_name = "Network Contributor"
  principal_id         = local.managed_identity_principal_id
}

resource "azurerm_role_assignment" "aks_identity_vm_contributor" {
  count = var.identity_type == "UserAssigned" && var.create_managed_identity ? 1 : 0

  scope                = data.azurerm_resource_group.main.id
  role_definition_name = "Virtual Machine Contributor"
  principal_id         = local.managed_identity_principal_id
}

# Role assignment for private DNS zone (cross-subscription)
resource "azurerm_role_assignment" "aks_identity_dns_zone_contributor" {
  count = var.private_dns_zone_id != null && var.private_dns_zone_id != "System" ? 1 : 0

  scope                = var.private_dns_zone_id
  role_definition_name = "Private DNS Zone Contributor"
  principal_id         = local.managed_identity_principal_id
}

# Blob Upload Managed Identity (conditional creation)
resource "azurerm_user_assigned_identity" "blob_upload_identity" {
  count = var.create_blob_upload_identity ? 1 : 0

  name                = var.blob_upload_identity_name != "" ? var.blob_upload_identity_name : "${var.cluster_name}-blob-upload-identity"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = data.azurerm_resource_group.main.location

  tags = merge(var.tags, { Created = formatdate("YYYY-MM-DD", timestamp()) })
  lifecycle {
    ignore_changes = [
      tags
    ]
  }
}

# Role assignment for blob upload identity - Storage Blob Data Contributor
resource "azurerm_role_assignment" "blob_upload_identity_storage_blob_data_contributor" {
  count = var.create_blob_upload_identity && var.storage_account_id_for_blob_role != "" ? 1 : 0

  scope                = var.storage_account_id_for_blob_role
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azurerm_user_assigned_identity.blob_upload_identity[0].principal_id

  depends_on = [azurerm_user_assigned_identity.blob_upload_identity]
}

# Federated Identity Credentials for Blob Upload Identity
resource "azurerm_federated_identity_credential" "blob_upload_identity" {
  for_each = var.create_blob_upload_identity && var.create_blob_upload_federated_credentials && var.oidc_issuer_enabled ? var.blob_upload_federated_credentials : {}

  name                = each.key
  resource_group_name = data.azurerm_resource_group.main.name
  parent_id           = azurerm_user_assigned_identity.blob_upload_identity[0].id
  audience            = ["api://AzureADTokenExchange"]
  issuer              = azurerm_kubernetes_cluster.main.oidc_issuer_url
  subject             = "system:serviceaccount:${each.value.namespace}:${each.value.service_account}"

  depends_on = [
    azurerm_user_assigned_identity.blob_upload_identity,
    azurerm_kubernetes_cluster.main
  ]
}

# Diagnostics for AKS
resource "azurerm_monitor_diagnostic_setting" "aks_diagnostics" {
  count                      = var.enable_aks_diagnostics ? 1 : 0
  name                       = "aks-diagnostics"
  target_resource_id         = azurerm_kubernetes_cluster.main.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  dynamic "enabled_log" {
    for_each = var.aks_diagnostic_log_categories
    content {
      category = enabled_log.value
    }
  }

  enabled_metric {
    category = "AllMetrics"
  }

  depends_on = [
    azurerm_kubernetes_cluster.main
  ]
}

# Azure RBAC Role Assignments for AKS Admin Group

# AKS Admin Group Role Assignment
resource "azurerm_role_assignment" "aks_admin_group" {
  count = var.enable_azure_ad_integration && var.enable_azure_rbac ? length(var.admin_group_object_ids) : 0

  scope                = azurerm_kubernetes_cluster.main.id
  role_definition_name = "Azure Kubernetes Service Cluster Admin Role"
  principal_id         = var.admin_group_object_ids[count.index]
}

# AKS User Group Role Assignment
resource "azurerm_role_assignment" "aks_user_group" {
  count = var.enable_azure_ad_integration && var.enable_azure_rbac ? length(var.admin_group_object_ids) : 0

  scope                = azurerm_kubernetes_cluster.main.id
  role_definition_name = "Azure Kubernetes Service Cluster User Role"
  principal_id         = var.admin_group_object_ids[count.index]
}

# Kubernetes RBAC - ClusterRoleBinding for Azure AD Admin Group
# resource "kubernetes_cluster_role_binding" "azure_ad_admin" {
#   count = var.enable_azure_ad_integration && var.enable_kubernetes_rbac ? length(var.admin_group_object_ids) : 0

#   metadata {
#     name = "azure-ad-admin-${count.index}"
#   }

#   role_ref {
#     api_group = "rbac.authorization.k8s.io"
#     kind      = "ClusterRole"
#     name      = "cluster-admin"
#   }

#   subject {
#     kind      = "Group"
#     name      = var.admin_group_object_ids[count.index] # Reference by index
#     api_group = "rbac.authorization.k8s.io"
#   }

#   depends_on = [azurerm_kubernetes_cluster.main]
# }

# Data Collection Endpoint for Managed Prometheus
resource "azurerm_monitor_data_collection_endpoint" "prometheus_dce" {
  count = var.enable_managed_prometheus_dce && var.existing_dce_id == null ? 1 : 0

  name                = "${var.dce_name_prefix}-${var.cluster_name}-prometheus"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = data.azurerm_resource_group.main.location

  description = "Managed Prometheus DCE for AKS cluster ${var.cluster_name}"

  tags = merge(var.tags, { Created = formatdate("YYYY-MM-DD", timestamp()) })
  lifecycle {
    ignore_changes = [
      tags
    ]
  }
}

# Data Collection Rule for Azure Monitor Prometheus
resource "azurerm_monitor_data_collection_rule" "prometheus" {
  count = var.enable_prometheus_monitoring && var.azure_monitor_workspace_id != null ? 1 : 0

  name                = "MSProm-${data.azurerm_resource_group.main.location}-${var.cluster_name}"
  resource_group_name = data.azurerm_resource_group.main.name
  location            = data.azurerm_resource_group.main.location

  data_collection_endpoint_id = local.dce_id
  kind                        = var.dcr_kind

  destinations {
    monitor_account {
      monitor_account_id = var.azure_monitor_workspace_id
      name               = "${var.cluster_name}-monitoring-account"
    }
  }

  data_flow {
    destinations = ["${var.cluster_name}-monitoring-account"]
    streams      = ["Microsoft-PrometheusMetrics"]
  }

  # Define Prometheus data source configuration
  data_sources {
    prometheus_forwarder {
      name    = "PrometheusDataSource"
      streams = ["Microsoft-PrometheusMetrics"]
    }
  }

  tags = merge(var.tags, { Created = formatdate("YYYY-MM-DD", timestamp()) })

  depends_on = [
    azurerm_kubernetes_cluster.main,
    azurerm_monitor_data_collection_endpoint.prometheus_dce,
  ]
  lifecycle {
    //prevent_destroy = true
    ignore_changes = [tags]
  }
}

# Associate Data Collection Rule with AKS cluster
resource "azurerm_monitor_data_collection_rule_association" "prometheus_aks" {
  count = var.enable_prometheus_monitoring && var.azure_monitor_workspace_id != null ? 1 : 0

  name                    = "${var.cluster_name}-prometheus-association"
  target_resource_id      = azurerm_kubernetes_cluster.main.id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.prometheus[0].id

  description = "Association between ${var.cluster_name} AKS cluster and Prometheus data collection rule"
  lifecycle {
    //prevent_destroy = true
  }
}

#Azure Managed Identity Role Assignment for ACR Pull
# Note: kubelet_identity is always created by AKS when using managed identity
resource "azurerm_role_assignment" "kubelet_acr_pull" {
  count = var.assign_acr_pull_role ? 1 : 0

  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id

  depends_on = [azurerm_kubernetes_cluster.main]
  lifecycle {
    //prevent_destroy = true
  }
}


# Lookup the managed resource group created by AKS
data "azurerm_resource_group" "aks_managed_rg" {
  name       = azurerm_kubernetes_cluster.main.node_resource_group
  depends_on = [azurerm_kubernetes_cluster.main]
}

# Lookup the AKS private DNS zone
data "azurerm_private_dns_zone" "aks_private_dns" {
  name = join(
    ".",
    slice(
      split(".", azurerm_kubernetes_cluster.main.private_fqdn),
      1,
      length(split(".", azurerm_kubernetes_cluster.main.private_fqdn))
    )
  )

  resource_group_name = data.azurerm_resource_group.aks_managed_rg.name

  depends_on = [azurerm_kubernetes_cluster.main]
}


# Create VNET links for all VNET IDs passed
resource "azurerm_private_dns_zone_virtual_network_link" "aks_api_vnet_link" {
  for_each = toset(var.dns_link_vnet_ids)

  name                  = "${azurerm_kubernetes_cluster.main.name}-vnet-link-${basename(each.key)}"
  resource_group_name   = data.azurerm_resource_group.aks_managed_rg.name
  private_dns_zone_name = data.azurerm_private_dns_zone.aks_private_dns.name
  virtual_network_id    = each.key
  registration_enabled  = false
  depends_on            = [azurerm_kubernetes_cluster.main]
}
