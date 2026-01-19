# =============================================================================
# DATA SOURCES CONFIGURATION
# =============================================================================
# This file contains all data source configurations for the AKS cluster
# Separated from main.tf for better organization and maintainability

# -------------------------------------------------------------------
# Resource Group Data Source
# -------------------------------------------------------------------
data "azurerm_resource_group" "rg-gcc" {
  name = "rg-gcc"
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
data "azurerm_virtual_network" "gcc_vnet" {
  name                = "vnet-gcc"
  resource_group_name = data.azurerm_resource_group.rg-gcc.name
}

# -------------------------------------------------------------------
# AKS Subnet Data Source
# -------------------------------------------------------------------
data "azurerm_subnet" "gcc_aks_subnet" {
  name                 = "subnet-aks"
  virtual_network_name = data.azurerm_virtual_network.gcc_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg-gcc.name
}

# -------------------------------------------------------------------
# Log Analytics Workspace Data Source
# -------------------------------------------------------------------
data "azurerm_log_analytics_workspace" "global_law" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

data "azurerm_log_analytics_workspace" "gcc_law" {
  name                = "gcc-law"
  resource_group_name = data.azurerm_resource_group.rg-gcc.name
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

data "azurerm_virtual_network" "vnet-devops" {
  name                = "vnet-devops"
  resource_group_name = "rg-devops"
  provider            = azurerm.devops
}

# Key Vault Secrets for AKS Plugins (disabled for local planning – require private access to kv-alef-devops)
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
# Client ID: 94676741-706d-44c9-a482-0c0c65552309
# The managed identity is created in the main resource group, not the node resource group
data "azurerm_user_assigned_identity" "kyverno_managed_identity" {
  name                = "${module.aks_cluster.cluster_name}-aks-identity"
  resource_group_name = data.azurerm_resource_group.rg-gcc.name
}

# -------------------------------------------------------------------
# GitHub Known Host Secret Data Source
# -------------------------------------------------------------------
# data "azurerm_key_vault_secret" "github_known_host" {
#   name         = "github-known-host"
#   key_vault_id = data.azurerm_key_vault.nprd_keyvault.id
# }

# -------------------------------------------------------------------
# CloudZero API Key Secret Data Source
# -------------------------------------------------------------------
# data "azurerm_key_vault_secret" "cloudzero_api_key" {
#   name         = "cloudzero-api-key"
#   key_vault_id = data.azurerm_key_vault.nprd_keyvault.id
# }

# Monitor Action Group Data Source (not needed while alerts are disabled)
data "azurerm_monitor_action_group" "alert_ag" {
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
  provider            = azurerm.connectivity
}

data "azurerm_virtual_network" "vnet-connectivity" {
  name                = "vnet-prod"
  resource_group_name = "rg-prod"
  provider            = azurerm.connectivity
}

# -------------------------------------------------------------------
# Global Shared Resource Group Data Source (Connectivity Subscription)
# -------------------------------------------------------------------
data "azurerm_resource_group" "global_shared" {
  name     = "global-shared"
  provider = azurerm.connectivity
}

# -------------------------------------------------------------------
# DNS Zone Data Source (gcc.alefed.com)
# -------------------------------------------------------------------
data "azurerm_dns_zone" "gcc_alefed_com" {
  name                = "gcc.alefed.com"
  resource_group_name = data.azurerm_resource_group.global_shared.name
  provider            = azurerm.connectivity
}

# data "azurerm_key_vault_secret" "kyverno_image_signing_certificate" {
#   name         = "alef-image-sign-self-cert"  # Certificate is also stored as a secret with the same name
#   key_vault_id = data.azurerm_key_vault.devops_keyvault.id
#   provider     = azurerm.devops
# }

# # External data source to extract public key from certificate using openssl
# # The certificate from Key Vault is in PEM format, we extract the public key
# # External data sources read input as JSON from stdin
# data "external" "extracted_public_key" {
#   program = ["bash", "-c", <<-EOT
#     # Read JSON input from stdin
#     read -r input
#     CERT=$(echo "$input" | jq -r '.certificate')
    
#     # Extract public key using openssl
#     PUBLIC_KEY=$(echo "$CERT" | openssl x509 -pubkey -noout 2>/dev/null)
    
#     # If openssl fails, try to use the certificate as-is (it might already be a public key)
#     if [ $? -ne 0 ] || [ -z "$PUBLIC_KEY" ]; then
#       PUBLIC_KEY="$CERT"
#     fi
    
#     # Output as JSON
#     echo "{\"public_key\": $(echo "$PUBLIC_KEY" | jq -Rs .)}"
#   EOT
#   ]
  
#   query = {
#     certificate = base64decode(data.azurerm_key_vault_secret.kyverno_image_signing_certificate.value)
#   }
  
#   depends_on = [data.azurerm_key_vault_secret.kyverno_image_signing_certificate]
# }