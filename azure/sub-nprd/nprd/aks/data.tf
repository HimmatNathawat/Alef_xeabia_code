# =============================================================================
# DATA SOURCES CONFIGURATION
# =============================================================================
# This file contains all data source configurations for the AKS cluster
# Separated from main.tf for better organization and maintainability

# -------------------------------------------------------------------
# Resource Group Data Source
# -------------------------------------------------------------------
data "azurerm_resource_group" "nprd_rg" {
  name = "rg-nprd"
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
  name                = "vnet-nprd"
  resource_group_name = data.azurerm_resource_group.nprd_rg.name
}

# -------------------------------------------------------------------
# AKS Subnet Data Source
# -------------------------------------------------------------------
data "azurerm_subnet" "nprd_aks_subnet" {
  name                 = "subnet-aks"
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.nprd_rg.name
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
}

# -------------------------------------------------------------------
# Key Vault Data Source
# -------------------------------------------------------------------
data "azurerm_key_vault" "nprd_keyvault" {
  name                = "kv-nprod"
  resource_group_name = "rg-nprd"
}

# -------------------------------------------------------------------
# AKS Cluster Data Source
# -------------------------------------------------------------------
data "azurerm_kubernetes_cluster" "cluster" {
  name                = "aks-nprd"
  resource_group_name = "rg-nprd"
}

# -------------------------------------------------------------------
# GitHub Known Host Secret Data Source
# -------------------------------------------------------------------
data "azurerm_key_vault_secret" "github_known_host" {
  name         = "github-known-host"
  key_vault_id = data.azurerm_key_vault.nprd_keyvault.id
}

# -------------------------------------------------------------------
# CloudZero API Key Secret Data Source
# -------------------------------------------------------------------
data "azurerm_key_vault_secret" "cloudzero_api_key" {
  name         = "cloudzero-api-key"
  key_vault_id = data.azurerm_key_vault.nprd_keyvault.id
}
