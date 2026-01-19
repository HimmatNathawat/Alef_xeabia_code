# Import the same AKS data used by your main code
data "azurerm_kubernetes_cluster" "cluster" {
  name                = "aks-ibdaa-perf"
  resource_group_name = "rg-ibdaa-prod"
}

data "azurerm_client_config" "current" {}
