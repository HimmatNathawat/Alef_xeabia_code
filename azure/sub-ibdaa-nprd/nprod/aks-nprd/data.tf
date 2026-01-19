# =============================================================================
# DATA SOURCES CONFIGURATION
# =============================================================================
# This file contains all data source configurations for the AKS cluster
# Separated from main.tf for better organization and maintainability

# -------------------------------------------------------------------
# Resource Group Data Source
# -------------------------------------------------------------------
data "azurerm_resource_group" "rg-ibdaa-nprod" {
  name = "rg-ibdaa-nprod"
}

# -------------------------------------------------------------------
# DevOps Resource Group Data Source
# -------------------------------------------------------------------
data "azurerm_resource_group" "devops_rg" {
  name     = "rg-devops"
  provider = azurerm.devops
}

# -------------------------------------------------------------------
# Azure Monitor Workspace Data Source
# -------------------------------------------------------------------
data "azurerm_monitor_workspace" "prometheus" {
  name                = "monitor-devops"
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

# -------------------------------------------------------------------
# Data Collection Endpoint Data Source
# -------------------------------------------------------------------
data "azurerm_monitor_data_collection_endpoint" "prometheus_dce" {
  name                = "MSProm-uaenorth-prometheus-devops"
  resource_group_name = data.azurerm_resource_group.devops_rg.name
  provider            = azurerm.devops
}

# -------------------------------------------------------------------
# Virtual Network Data Source
# -------------------------------------------------------------------
data "azurerm_virtual_network" "nprd_vnet" {
  name                = "vnet-ibdaa-nprod"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-nprod.name
}

# -------------------------------------------------------------------
# AKS Subnet Data Source
# -------------------------------------------------------------------
data "azurerm_subnet" "nprd_aks_subnet" {
  name                 = "subnet-aks"
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg-ibdaa-nprod.name
}

# -------------------------------------------------------------------
# Log Analytics Workspace Data Source
# -------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "nprd_law" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

# -------------------------------------------------------------------
# Container Registry Data Source
# -------------------------------------------------------------------
data "azurerm_container_registry" "nprd_acr" {
  name                = "ibdaanprdcr"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-nprod.name
}

# -------------------------------------------------------------------
# Key Vault Data Source
# -------------------------------------------------------------------
data "azurerm_key_vault" "nprd_keyvault" {
  name                = "kv-ibdaa-nprod"
  resource_group_name = "rg-ibdaa-nprod"
}

# -------------------------------------------------------------------
# AKS Cluster Data Source
# -------------------------------------------------------------------
data "azurerm_kubernetes_cluster" "cluster" {
  name                = "ibdaa-aks-nprd"
  resource_group_name = "rg-ibdaa-nprod"
  depends_on          = [module.aks_cluster]
}


data "azurerm_user_assigned_identity" "ibdaa_aks_nprd_01_mi" {
  name                = "ibdaa-aks-nprd-01-uami"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-nprod.name
}

data "azurerm_virtual_network" "vnet-devops" {
  name                = "vnet-devops"
  resource_group_name = "rg-devops"
  provider            = azurerm.devops
}

# -------------------------------------------------------------------
# GitHub Known Host Secret Data Source
# -------------------------------------------------------------------
# data "azurerm_key_vault_secret" "github_known_host" {
#   name         = "github-known-host"
#   key_vault_id = data.azurerm_key_vault.nprd_keyvault.id
# }

# # -------------------------------------------------------------------
# # CloudZero API Key Secret Data Source
# # -------------------------------------------------------------------
# data "azurerm_key_vault_secret" "cloudzero_api_key" {
#   name         = "cloudzero-api-key"
#   key_vault_id = data.azurerm_key_vault.nprd_keyvault.id
# }

# -------------------------------------------------------------------
# Monitor Action Group Data Source
# -------------------------------------------------------------------
data "azurerm_monitor_action_group" "alert_ag" {
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

data "azurerm_log_analytics_workspace" "law_ibdaa_nprd" {
  name                = "law-ibdaa-nprod"
  resource_group_name = "rg-ibdaa-nprod"
}