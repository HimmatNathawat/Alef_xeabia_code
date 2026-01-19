# AKS Module Outputs

# Cluster Information

output "cluster_id" {
  description = "The ID of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.id
}

output "cluster_name" {
  description = "The name of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.name
}

output "cluster_fqdn" {
  description = "The FQDN of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.fqdn
}

output "cluster_private_fqdn" {
  description = "The private FQDN of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.private_fqdn
}

output "cluster_endpoint" {
  description = "The endpoint of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.kube_config[0].host
}

output "cluster_portal_fqdn" {
  description = "The portal FQDN of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.portal_fqdn
}

output "cluster_private_dns_zone_id" {
  description = "The private DNS zone ID of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.private_dns_zone_id
}

# Kubernetes Configuration
output "kube_config" {
  description = "Kubernetes configuration"
  value       = azurerm_kubernetes_cluster.main.kube_config_raw
  sensitive   = true
}

output "kube_config_admin" {
  description = "Kubernetes configuration"
  value       = azurerm_kubernetes_cluster.main.kube_admin_config_raw
  sensitive   = true
}

output "kube_config_host" {
  description = "Kubernetes cluster host"
  value       = azurerm_kubernetes_cluster.main.kube_config[0].host
  sensitive   = true
}

output "kube_config_client_certificate" {
  description = "Kubernetes client certificate"
  value       = azurerm_kubernetes_cluster.main.kube_config[0].client_certificate
  sensitive   = true
}

output "kube_config_client_key" {
  description = "Kubernetes client key"
  value       = azurerm_kubernetes_cluster.main.kube_config[0].client_key
  sensitive   = true
}

output "kube_config_cluster_ca_certificate" {
  description = "Kubernetes cluster CA certificate"
  value       = azurerm_kubernetes_cluster.main.kube_config[0].cluster_ca_certificate
  sensitive   = false
}
output "kube_token" {
  description = "Kubernetes cluster token"
  value       = azurerm_kubernetes_cluster.main.kube_config[0].password
  sensitive   = true
}

# Identity Information
output "kubelet_identity" {
  description = "Kubelet identity"
  value       = azurerm_kubernetes_cluster.main.kubelet_identity
}

output "kubelet_identity_client_id" {
  description = "Kubelet identity client ID (for use in ConfigMaps, etc.)"
  value       = azurerm_kubernetes_cluster.main.kubelet_identity[0].client_id
}

output "kubelet_identity_object_id" {
  description = "Kubelet identity object ID (principal ID)"
  value       = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
}

output "kubelet_identity_resource_id" {
  description = "Kubelet identity resource ID"
  value       = azurerm_kubernetes_cluster.main.kubelet_identity[0].user_assigned_identity_id
}

output "kubelet_identity_resource_group_name" {
  description = "Resource group name where the kubelet identity (agentpool managed identity) resides - uses managed resource group"
  value       = azurerm_kubernetes_cluster.main.node_resource_group
}

output "identity" {
  description = "Cluster identity"
  value       = azurerm_kubernetes_cluster.main.identity
}

output "user_assigned_identity_id" {
  description = "User assigned identity ID"
  value       = local.managed_identity_id
}

output "user_assigned_identity_principal_id" {
  description = "User assigned identity principal ID"
  value       = local.managed_identity_principal_id
}

output "user_assigned_identity_client_id" {
  description = "User assigned identity client ID (for use in ConfigMaps, etc.)"
  value = var.identity_type == "UserAssigned" ? (
    var.create_managed_identity ? azurerm_user_assigned_identity.aks_identity[0].client_id : data.azurerm_user_assigned_identity.existing_identity[0].client_id
  ) : null
}

# Network Information
output "node_resource_group" {
  description = "The name of the resource group containing the node pools"
  value       = azurerm_kubernetes_cluster.main.node_resource_group
}

output "network_profile" {
  description = "Network profile of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.network_profile
}

# Node Pools Information
output "default_node_pool" {
  description = "Default node pool information"
  value       = azurerm_kubernetes_cluster.main.default_node_pool
}

output "user_node_pools" {
  description = "User node pools information"
  value       = azurerm_kubernetes_cluster_node_pool.user_pools
}

# OIDC Information
output "oidc_issuer_url" {
  description = "OIDC issuer URL"
  value       = azurerm_kubernetes_cluster.main.oidc_issuer_url
}

output "workload_identity_enabled" {
  description = "Whether workload identity is enabled on the AKS cluster"
  value       = var.workload_identity_enabled
}

output "oidc_issuer_enabled" {
  description = "Whether OIDC issuer is enabled on the AKS cluster"
  value       = var.oidc_issuer_enabled
}


# Add-ons Information (deprecated - use individual addon outputs)
# output "addon_profile" {
#   description = "Add-on profile of the AKS cluster"
#   value       = azurerm_kubernetes_cluster.main.addon_profile
# }

# RBAC Information (deprecated - use individual RBAC outputs)
# output "role_based_access_control" {
#   description = "RBAC configuration"
#   value       = azurerm_kubernetes_cluster.main.role_based_access_control
# }

# Maintenance Information
output "maintenance_window" {
  description = "Maintenance window configuration"
  value       = azurerm_kubernetes_cluster.main.maintenance_window
}

# Security Information (deprecated - use individual security outputs)
# output "security_profile" {
#   description = "Security profile of the AKS cluster"
#   value       = azurerm_kubernetes_cluster.main.security_profile
# }

# Workload Identity Information (deprecated - use individual workload identity outputs)
# output "workload_identity" {
#   description = "Workload identity configuration"
#   value       = azurerm_kubernetes_cluster.main.workload_identity
# }

# Key Vault Secrets Provider Information
output "key_vault_secrets_provider" {
  description = "Key Vault secrets provider configuration"
  value       = azurerm_kubernetes_cluster.main.key_vault_secrets_provider
}

# Monitoring Information
output "monitor_metrics" {
  description = "Monitor metrics configuration"
  value       = azurerm_kubernetes_cluster.main.monitor_metrics
}

# Resource Group Information
output "resource_group_name" {
  description = "Resource group name"
  value       = azurerm_kubernetes_cluster.main.resource_group_name
}

output "location" {
  description = "Location of the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.location
}

# Tags
output "tags" {
  description = "Tags applied to the AKS cluster"
  value       = azurerm_kubernetes_cluster.main.tags
}

# Team Namespaces - MOVED TO MAIN CONFIGURATION
# These outputs are now handled in the main AKS configuration

# Registry Secrets
# COMMENTED OUT - null_resource blocks disabled
# output "registry_secrets_created" {
#   description = "Whether registry secrets were created"
#   value       = var.create_registry_secrets
# }

# ACR Integration Status
output "acr_integration_enabled" {
  description = "Whether ACR integration is enabled via role assignment"
  value       = var.assign_acr_pull_role
}
# Azure Monitor Prometheus Integration
output "monitor_metrics_enabled" {
  description = "Whether monitor metrics are enabled for the AKS cluster"
  value       = var.enable_monitor_metrics
}

output "prometheus_dcr_id" {
  description = "ID of the Data Collection Rule for Prometheus"
  value       = var.enable_prometheus_monitoring && var.azure_monitor_workspace_id != null ? azurerm_monitor_data_collection_rule.prometheus[0].id : null
}

output "prometheus_dcr_name" {
  description = "Name of the Data Collection Rule for Prometheus"
  value       = var.enable_prometheus_monitoring && var.azure_monitor_workspace_id != null ? azurerm_monitor_data_collection_rule.prometheus[0].name : null
}

output "prometheus_dce_id" {
  description = "ID of the Data Collection Endpoint for managed Prometheus"
  value       = var.existing_dce_id != null ? var.existing_dce_id : (var.enable_managed_prometheus_dce && var.existing_dce_id == null ? azurerm_monitor_data_collection_endpoint.prometheus_dce[0].id : null)
}

output "prometheus_dce_name" {
  description = "Name of the Data Collection Endpoint for managed Prometheus"
  value       = var.existing_dce_id != null ? null : (var.enable_managed_prometheus_dce ? azurerm_monitor_data_collection_endpoint.prometheus_dce[0].name : null)
}

output "prometheus_dcr_kind" {
  description = "Kind of the Data Collection Rule for Prometheus"
  value       = var.dcr_kind
}

# Blob Upload Managed Identity Outputs
output "blob_upload_identity_id" {
  description = "The ID of the blob upload managed identity (if created)"
  value       = var.create_blob_upload_identity ? azurerm_user_assigned_identity.blob_upload_identity[0].id : null
}

output "blob_upload_identity_principal_id" {
  description = "The Principal ID of the blob upload managed identity (if created)"
  value       = var.create_blob_upload_identity ? azurerm_user_assigned_identity.blob_upload_identity[0].principal_id : null
}

output "blob_upload_identity_client_id" {
  description = "The Client ID of the blob upload managed identity (if created)"
  value       = var.create_blob_upload_identity ? azurerm_user_assigned_identity.blob_upload_identity[0].client_id : null
}

output "blob_upload_identity_name" {
  description = "The name of the blob upload managed identity (if created)"
  value       = var.create_blob_upload_identity ? azurerm_user_assigned_identity.blob_upload_identity[0].name : null
}
