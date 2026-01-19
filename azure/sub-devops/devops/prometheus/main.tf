locals {
  tags = {
    Purpose     = "devops"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Low"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_resource_group" "devops" {
  name = "rg-devops"
}

module "monitor" {
  source                  = "../../../../module/azure/monitor-workspace"
  name                    = "monitor-devops"
  resource_group_name     = data.azurerm_resource_group.devops.name
  location                = data.azurerm_resource_group.devops.location
  tags                    = local.tags
  create_new_workspace    = true
  enable_managed_grafana  = true

  data_collection_endpoints = {
    prom = {
      name        = "MSProm-${data.azurerm_resource_group.devops.location}-prometheus-devops"
      kind        = "Linux"
      description = "Data Collection Endpoint for Prometheus metrics"
      tags        = local.tags
    }
  }
}
