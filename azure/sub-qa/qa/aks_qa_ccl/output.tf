# Outputs for AKS Configuration

# Cluster Information
output "cluster_id" {
  description = "The ID of the AKS cluster"
  value       = module.aks_cluster.cluster_id
}

output "cluster_name" {
  description = "The name of the AKS cluster"
  value       = module.aks_cluster.cluster_name
}

output "cluster_fqdn" {
  description = "The FQDN of the AKS cluster"
  value       = module.aks_cluster.cluster_fqdn
}

output "cluster_private_fqdn" {
  description = "The private FQDN of the AKS cluster"
  value       = module.aks_cluster.cluster_private_fqdn
}

# Kubernetes Configuration
output "kube_config_host" {
  description = "Kubernetes cluster host"
  value       = module.aks_cluster.kube_config_host
  sensitive   = true
}

output "kube_config_client_certificate" {
  description = "Kubernetes client certificate"
  value       = module.aks_cluster.kube_config_client_certificate
  sensitive   = true
}

output "kube_config_client_key" {
  description = "Kubernetes client key"
  value       = module.aks_cluster.kube_config_client_key
  sensitive   = true
}

output "kube_config_cluster_ca_certificate" {
  description = "Kubernetes cluster CA certificate"
  value       = module.aks_cluster.kube_config_cluster_ca_certificate
  sensitive   = true
}

# Identity Information
output "kubelet_identity" {
  description = "Kubelet identity"
  value       = module.aks_cluster.kubelet_identity
}

output "user_assigned_identity_id" {
  description = "User assigned identity ID"
  value       = module.aks_cluster.user_assigned_identity_id
}

output "user_assigned_identity_principal_id" {
  description = "User assigned identity principal ID"
  value       = module.aks_cluster.user_assigned_identity_principal_id
}

# Network Information
output "node_resource_group" {
  description = "The name of the resource group containing the node pools"
  value       = module.aks_cluster.node_resource_group
}

output "network_profile" {
  description = "Network profile of the AKS cluster"
  value       = module.aks_cluster.network_profile
}

# Node Pools Information
output "default_node_pool" {
  description = "Default node pool information"
  value       = module.aks_cluster.default_node_pool
}

output "user_node_pools" {
  description = "User node pools information"
  value       = module.aks_cluster.user_node_pools
}

# OIDC Information
output "oidc_issuer_url" {
  description = "OIDC issuer URL"
  value       = module.aks_cluster.oidc_issuer_url
}

# Maintenance Information
output "maintenance_window" {
  description = "Maintenance window configuration"
  value       = module.aks_cluster.maintenance_window
}

# Monitoring Information
output "monitor_metrics" {
  description = "Monitor metrics configuration"
  value       = module.aks_cluster.monitor_metrics
}

# Resource Group Information
output "resource_group_name" {
  description = "Resource group name"
  value       = module.aks_cluster.resource_group_name
}

output "location" {
  description = "Location of the AKS cluster"
  value       = module.aks_cluster.location
}

# Subscription Information
output "subscription_id" {
  description = "Azure subscription ID"
  value       = data.azurerm_client_config.current.subscription_id
}


# Container Registry Information
output "container_registry_id" {
  description = "Container registry ID"
  value       = data.azurerm_container_registry.devops_acr.id
}

output "acr_integration_enabled" {
  description = "Whether ACR integration is enabled via role assignment"
  value       = module.aks_cluster.acr_integration_enabled
}

output "aks_admin_group_id" {
  description = "Object ID of AKS Admin group"
  value       = module.aks_azuread_groups.group_object_ids
}
output "container_registry_login_server" {
  description = "Container registry login server"
  value       = data.azurerm_container_registry.devops_acr.login_server
}

# Log Analytics Information
output "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID"
  value       = data.azurerm_log_analytics_workspace.qa_law.id
}

# Tags
output "tags" {
  description = "Tags applied to the AKS cluster"
  value       = module.aks_cluster.tags
}

# resource "local_file" "debug_host" {
#   content  = data.azurerm_kubernetes_cluster.cluster.kube_config[0].host
#   filename = "debug-host.txt"
# }