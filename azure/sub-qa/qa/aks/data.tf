# =============================================================================
# DATA SOURCES CONFIGURATION
# =============================================================================
# This file contains all data source configurations for the AKS cluster
# Separated from main.tf for better organization and maintainability

# -------------------------------------------------------------------
# Resource Group Data Source
# -------------------------------------------------------------------
data "azurerm_resource_group" "qa_rg" {
  name = "rg-qa"
}

# -------------------------------------------------------------------
# Log Analytics Workspace Data Source
# -------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "global_law" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

# -------------------------------------------------------------------
# Virtual Network Data Sources
# -------------------------------------------------------------------
data "azurerm_virtual_network" "qa_vnet" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.qa_rg.name
}

data "azurerm_virtual_network" "vnet-devops" {
  name                = "vnet-devops"
  resource_group_name = "rg-devops"
  provider            = azurerm.devops
}

# data "azurerm_virtual_network" "vnet-nprd" {
#   name                = "vnet-nprd"
#   resource_group_name = "rg-nprd"
#   provider            = azurerm.nprd
# }

data "azurerm_virtual_network" "vnet-connectivity" {
  name                = "vnet-nprod"
  resource_group_name = "rg-nprod"
  provider            = azurerm.connectivity
}

# -------------------------------------------------------------------
# AKS Subnet Data Source
# -------------------------------------------------------------------
data "azurerm_subnet" "qa_aks_subnet" {
  name                 = "subnet-aks"
  virtual_network_name = data.azurerm_virtual_network.qa_vnet.name
  resource_group_name  = data.azurerm_resource_group.qa_rg.name
}

# -------------------------------------------------------------------
# Log Analytics Workspace Data Source
# -------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "qa_law" {
  name                = "law-qa"
  resource_group_name = "rg-qa"
}

# -------------------------------------------------------------------
# DevOps Resource Group Data Source
# -------------------------------------------------------------------
data "azurerm_resource_group" "devops_rg" {
  name     = "rg-devops"
  provider = azurerm.devops
}

# -------------------------------------------------------------------
# Azure Monitor Workspace Data Source (Prometheus)
# -------------------------------------------------------------------
data "azurerm_monitor_workspace" "prometheus" {
  name                = "monitor-devops"
  resource_group_name = data.azurerm_resource_group.devops_rg.name
  provider            = azurerm.devops
}

# -------------------------------------------------------------------
# Data Collection Endpoint Data Source (Prometheus)
# -------------------------------------------------------------------
data "azurerm_monitor_data_collection_endpoint" "prometheus_dce" {
  name                = "MSProm-uaenorth-prometheus-devops"
  resource_group_name = data.azurerm_resource_group.devops_rg.name
  provider            = azurerm.devops
}

# -------------------------------------------------------------------
# Grafana Workspace Data Source
# -------------------------------------------------------------------
data "azurerm_dashboard_grafana" "grafana" {
  name                = "mg-monitor"
  resource_group_name = data.azurerm_resource_group.devops_rg.name
  provider            = azurerm.devops
}

data "azurerm_kubernetes_cluster" "cluster" {
  name                = module.aks_cluster.cluster_name
  resource_group_name = "rg-qa"
  depends_on          = [module.aks_cluster]
}

# -------------------------------------------------------------------
# Container Registry Data Source
# -------------------------------------------------------------------
data "azurerm_container_registry" "devops_acr" {
  name                = "alefdevopsacrprd"
  resource_group_name = "rg-devops"
  provider            = azurerm.devops
}

# -------------------------------------------------------------------
# Key Vault Data Source
# -------------------------------------------------------------------
data "azurerm_key_vault" "devops_keyvault" {
  name                = "kv-alef-devops"
  resource_group_name = "rg-devops"
  provider            = azurerm.devops
}

# -------------------------------------------------------------------
# Key Vault Secrets for AKS Plugins
# -------------------------------------------------------------------
data "azurerm_key_vault_secret" "github_known_host" {
  name         = "github-known-host"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}

data "azurerm_key_vault_secret" "cloudzero_api_key" {
  name         = "cloudzero-api-key"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}

data "azurerm_key_vault_secret" "datadog_api_key" {
  name         = "azure-qa-datadog-api-key"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}

data "azurerm_key_vault_secret" "datadog_app_key" {
  name         = "azure-qa-datadog-api-key-id"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}

data "azurerm_key_vault_secret" "gremlin_team_secret" {
  count = 0 # Change to 1 if secret exists in Key Vault

  name         = "azure-qa-gremlin-team-secret"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}

data "azurerm_monitor_action_group" "alert_ag" {
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

# -------------------------------------------------------------------
# Connectivity Resource Group Data Source
# -------------------------------------------------------------------
data "azurerm_resource_group" "connectivity" {
  name     = "global-shared"
  provider = azurerm.connectivity
}

# -------------------------------------------------------------------
# DNS Zone Data Source (Connectivity Subscription)
# -------------------------------------------------------------------
data "azurerm_dns_zone" "int_alefed_com" {
  name                = "int.alefed.com"
  resource_group_name = data.azurerm_resource_group.connectivity.name
  provider            = azurerm.connectivity
}

# # -------------------------------------------------------------------
# # Load Balancer Resources Data Source (for alerts)
# # -------------------------------------------------------------------
# data "azurerm_resources" "aks_lb_resources" {
#   type                = "Microsoft.Network/loadBalancers"
#   resource_group_name = module.aks_cluster.node_resource_group
#   depends_on          = [module.aks_cluster]
# }

# # -------------------------------------------------------------------
# # VMSS Resources Data Source (for alerts)
# # -------------------------------------------------------------------
# data "azurerm_resources" "aks_vmss_resources" {
#   type                = "Microsoft.Compute/virtualMachineScaleSets"
#   resource_group_name = module.aks_cluster.node_resource_group
#   depends_on          = [module.aks_cluster]
# }
# Defender Log Analytics Workspace - Commented out as it doesn't exist
# data "azurerm_log_analytics_workspace" "defender_law" {
#   name                = "DefaultWorkspace-843c0b86-b0e0-4477-8a7c-e0d4009f8002-DXB"
#   resource_group_name = "defaultresourcegroup-dxb"
#   provider            = azurerm
# }

data "azurerm_key_vault_secret" "dockerhub_registry_config_json" {
  name         = "dockerhub-registrypullsecret"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}

# -------------------------------------------------------------------
# Key Vault Certificate for Kyverno Notary Policy
# -------------------------------------------------------------------
# Read certificate from Key Vault: kv-alef-devops/certificates/alefed-com/8f71d372dc124fdfaee4fbd92b0a9076
data "azurerm_key_vault_certificate" "alefed_com_notary_cert" {
  name         = "alefed-com"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  version      = "8f71d372dc124fdfaee4fbd92b0a9076"
  provider     = azurerm.devops
}

# Also read the certificate as a secret (contains the full PEM certificate)
data "azurerm_key_vault_secret" "alefed_com_notary_cert_secret" {
  name         = "alefed-com"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  version      = "8f71d372dc124fdfaee4fbd92b0a9076"
  provider     = azurerm.devops
}

# -------------------------------------------------------------------
# Managed Identity for Kyverno Workload Identity
# -------------------------------------------------------------------
# Data source to get the AKS cluster managed identity used by Kyverno
# Client ID: 58b99cc9-ff47-49a8-afd0-e8867c912779
# The managed identity is created in the main resource group, not the node resource group
data "azurerm_user_assigned_identity" "kyverno_managed_identity" {
  name                = "${module.aks_cluster.cluster_name}-aks-identity"
  resource_group_name = data.azurerm_resource_group.qa_rg.name
}