# =============================================================================
# DATA SOURCES CONFIGURATION
# =============================================================================
# This file contains all data source configurations for the AKS cluster
# Separated from main.tf for better organization and maintainability

# -------------------------------------------------------------------
# Resource Group Data Source
# -------------------------------------------------------------------
data "azurerm_resource_group" "rg-bg-nprod" {
  name = "rg-bg-nprod"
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
  name                = "vnet-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg-bg-nprod.name
}

# -------------------------------------------------------------------
# AKS Subnet Data Source
# -------------------------------------------------------------------
data "azurerm_subnet" "nprd_aks_subnet" {
  name                 = "subnet-aks"
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg-bg-nprod.name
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
  name                = "alefnprdcr"
  resource_group_name = "rg-nprd"
  provider            = azurerm.sub-nprd
}

# -------------------------------------------------------------------
# Key Vault Data Source
# -------------------------------------------------------------------
data "azurerm_key_vault" "nprd_keyvault" {
  name                = "kv-bg-nprod"
  resource_group_name = "rg-bg-nprod"
}

data "azurerm_key_vault" "devops_keyvault" {
  name                = "kv-alef-devops"
  resource_group_name = "rg-devops"
  provider            = azurerm.devops
}

# -------------------------------------------------------------------
# AKS Cluster Data Source
# -------------------------------------------------------------------
data "azurerm_kubernetes_cluster" "cluster" {
  name                = "aks-bgd-soda-nprd"
  resource_group_name = "rg-bg-nprod"
  depends_on          = [module.aks_cluster]
}

data "azurerm_key_vault_secret" "soda-api-key-id" {
  name         = "soda-apikey-id"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}

data "azurerm_key_vault_secret" "soda-api-key-secret" {
  name         = "soda-apikey-secret"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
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