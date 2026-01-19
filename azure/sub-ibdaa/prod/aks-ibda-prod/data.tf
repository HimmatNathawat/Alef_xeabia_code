# =============================================================================
# DATA SOURCES CONFIGURATION
# =============================================================================
# This file contains all data source configurations for the AKS cluster
# Separated from main.tf for better organization and maintainability

# -------------------------------------------------------------------
# Resource Group Data Source
# -------------------------------------------------------------------
data "azurerm_resource_group" "rg-ibdaa-prod" {
  name = "rg-ibdaa-prod"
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
data "azurerm_virtual_network" "vnet" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-prod.name
}

# -------------------------------------------------------------------
# AKS Subnet Data Source
# -------------------------------------------------------------------
data "azurerm_subnet" "nprd_aks_subnet" {
  name                 = "subnet-aks"
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = data.azurerm_resource_group.rg-ibdaa-prod.name
}

# -------------------------------------------------------------------
# Log Analytics Workspace Data Source
# -------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "law" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

# -------------------------------------------------------------------
# Container Registry Data Source
# -------------------------------------------------------------------
data "azurerm_container_registry" "acr" {
  name                = "ibdaaprodcr"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-prod.name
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
# AKS Cluster Data Source
# -------------------------------------------------------------------
data "azurerm_kubernetes_cluster" "cluster" {
  name                = "aks-ibdaa-prod"
  resource_group_name = "rg-ibdaa-prod"
  depends_on          = [module.aks_cluster]
}

data "azurerm_user_assigned_identity" "aks-ibdaa-1-18-uami" {
  name                = "aks-ibdaa-1-18-uami"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-prod.name
}

# # -------------------------------------------------------------------
# # CloudZero API Key Secret Data Source
# # -------------------------------------------------------------------
data "azurerm_key_vault_secret" "cloudzero_api_key" {
  name         = "cloudzero-api-key"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}
# # -------------------------------------------------------------------
# # DataDog API Key Secret Data Source
# # -------------------------------------------------------------------
data "azurerm_key_vault_secret" "datadog_api_key" {
  name         = "azure-ibdaa-api-key"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}

# -------------------------------------------------------------------
# Global Shared Resource Group Data Source (Connectivity Subscription)
# -------------------------------------------------------------------
data "azurerm_resource_group" "global_shared" {
  name     = "global-shared"
  provider = azurerm.connectivity
}

data "azurerm_virtual_network" "vnet-devops" {
  name                = "vnet-devops"
  resource_group_name = "rg-devops"
  provider            = azurerm.devops
}

data "azurerm_virtual_network" "vnet-connectivity" {
  name                = "vnet-prod"
  resource_group_name = "rg-prod"
  provider            = azurerm.connectivity
}

# -------------------------------------------------------------------
# Monitor Action Group Data Source
# -------------------------------------------------------------------
data "azurerm_monitor_action_group" "alert_ag" {
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

data "azurerm_key_vault_secret" "docker-secret" {
  name         = "dockerhub-registrypullsecret"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
} 


data "azurerm_log_analytics_workspace" "law_ibdaa" {
  name                = "law-ibdaa-prod"
  resource_group_name = "rg-ibdaa-prod"
}

# -------------------------------------------------------------------
# Storage Account Data Source for Blob Upload Identity
# -------------------------------------------------------------------
data "azurerm_storage_account" "ibdaaprod_saapplication" {
  name                = "ibdaaprodsaapplication"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-prod.name
}

# -------------------------------------------------------------------
# DNS Zone Data Source (gcc.alefed.com)
# -------------------------------------------------------------------
data "azurerm_dns_zone" "abjadiyat_com" {
  name                = "abjadiyat.com"
  resource_group_name = data.azurerm_resource_group.global_shared.name
  provider            = azurerm.connectivity
}