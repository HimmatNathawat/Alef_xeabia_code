data "azurerm_resource_group" "rg-ibdaa-prod" {
  name = "rg-ibdaa-prod"
}

data "azurerm_resource_group" "devops_rg" {
  name     = "rg-devops"
  provider = azurerm.devops
}
data "azurerm_monitor_workspace" "prometheus" {
  name                = "monitor-devops"
  resource_group_name = data.azurerm_resource_group.devops_rg.name
  provider            = azurerm.devops
}

data "azurerm_dashboard_grafana" "grafana" {
  name                = "mg-monitor"
  resource_group_name = data.azurerm_resource_group.devops_rg.name
  provider            = azurerm.devops
}
data "azurerm_monitor_data_collection_endpoint" "prometheus_dce" {
  name                = "MSProm-uaenorth-prometheus-devops"
  resource_group_name = data.azurerm_resource_group.devops_rg.name
  provider            = azurerm.devops
}

data "azurerm_virtual_network" "vnet" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-prod.name
}

data "azurerm_subnet" "nprd_aks_subnet" {
  name                 = "subnet-aks-perf"
  virtual_network_name = data.azurerm_virtual_network.vnet.name
  resource_group_name  = data.azurerm_resource_group.rg-ibdaa-prod.name
}

data "azurerm_log_analytics_workspace" "law" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}
data "azurerm_container_registry" "acr" {
  name                = "ibdaaprodcr"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-prod.name
}
data "azurerm_key_vault" "devops_keyvault" {
  name                = "kv-alef-devops"
  resource_group_name = "rg-devops"
  provider            = azurerm.devops
}
data "azurerm_kubernetes_cluster" "cluster" {
  name                = "aks-ibdaa-perf"
  resource_group_name = "rg-ibdaa-prod"
  depends_on          = [module.aks_cluster]
}
data "azurerm_user_assigned_identity" "aks-ibdaa-1-18-uami" {
  name                = "aks-ibdaa-1-18-uami"
  resource_group_name = data.azurerm_resource_group.rg-ibdaa-prod.name
}

data "azuread_groups" "aks-admin-group" {
  display_names    = ["AKS-Admin-IBDAA-PROD"]
  security_enabled = true
}
data "azurerm_key_vault_secret" "cloudzero_api_key" {
  name         = "cloudzero-api-key"
  key_vault_id = data.azurerm_key_vault.devops_keyvault.id
  provider     = azurerm.devops
}

data "azurerm_key_vault_secret" "datadog_api_key" {
  name         = "azure-ibdaa-api-key"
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


data "azurerm_log_analytics_workspace" "law_ibdaa" {
  name                = "law-ibdaa-prod"
  resource_group_name = "rg-ibdaa-prod"
}

# -------------------------------------------------------------------
# Global Shared Resource Group Data Source (Connectivity Subscription)
# -------------------------------------------------------------------
data "azurerm_resource_group" "global_shared" {
  name     = "global-shared"
  provider = azurerm.connectivity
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

