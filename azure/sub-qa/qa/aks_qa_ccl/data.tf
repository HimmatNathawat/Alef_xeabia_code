# =============================================================================
# DATA SOURCES CONFIGURATION
# =============================================================================
# Centralized data source definition for aks-ccl-qa

# -------------------------------------------------------------------
# Resource Group Data Source
# -------------------------------------------------------------------
data "azurerm_resource_group" "qa_rg" {
  name = "rg-qa"
}

# -------------------------------------------------------------------
# Virtual Network Data Source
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

# -------------------------------------------------------------------
# AKS Subnet Data Source (CCL-specific)
# -------------------------------------------------------------------
data "azurerm_subnet" "qa_aks_subnet" {
  name                 = "subnet-aks-ccl" # Specific to CCL QA cluster
  virtual_network_name = data.azurerm_virtual_network.qa_vnet.name
  resource_group_name  = data.azurerm_resource_group.qa_rg.name
}

# -------------------------------------------------------------------
# Log Analytics Workspace Data Source
# -------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "qa_law" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

# -------------------------------------------------------------------
# DevOps Resource Group (needed for Prometheus/Grafana)
# -------------------------------------------------------------------
data "azurerm_resource_group" "devops_rg" {
  name     = "rg-devops"
  provider = azurerm.devops
}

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

data "azurerm_dns_zone" "old_alefed_com" {
  name                = "old.alefed.com"
  resource_group_name = data.azurerm_resource_group.connectivity.name
  provider            = azurerm.connectivity
}

# -------------------------------------------------------------------
# Azure Monitor Workspace (Prometheus)
# -------------------------------------------------------------------
data "azurerm_monitor_workspace" "prometheus" {
  name                = "monitor-devops"
  resource_group_name = data.azurerm_resource_group.devops_rg.name
  provider            = azurerm.devops
}

# -------------------------------------------------------------------
# Data Collection Endpoint (Prometheus DCE)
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

data "azurerm_kubernetes_cluster" "cluster" {
  name                = "aks-ccl-qa"
  resource_group_name = "rg-qa"

}

data "azurerm_key_vault_secret" "cloudzero_api_key" {
  name         = "cloudzero-api-key"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}

data "azurerm_key_vault_secret" "github_known_host" {
  name         = "github-known-host"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}
data "azurerm_monitor_action_group" "alert_ag" {
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

data "azurerm_log_analytics_workspace" "defender_law" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

# data "azurerm_key_vault_secret" "docker-secret" {
#   name         = "docker-secret"
#   key_vault_id = data.azurerm_key_vault.devops_keyvault.id
#   provider     = azurerm.devops
# }