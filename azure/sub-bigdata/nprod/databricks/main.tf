########################################
# Root Module – Databricks Deployment
# - Deploy NSGs
# - Deploy Databricks workspace
# - Create Private Endpoints (sequentially)
########################################

locals {
  tags = {
    Purpose     = "dbw-bigdata-nonprod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    Created     = formatdate("YYYY-MM-DD", timestamp())
    ModifiedBy  = "OpenTofu"
    OrcaScan    = "false"
  }
}

# --------------------------
# Data Sources
# --------------------------
data "azurerm_resource_group" "rg_nprd" {
  name = "rg-bg-nprod"
}

data "azurerm_resource_group" "rg_monitoring" {
  provider = azurerm.global_shared
  name     = "rg-monitoring"
}

data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = data.azurerm_resource_group.rg_monitoring.name
}

data "azurerm_virtual_network" "nprd_vnet" {
  name                = "vnet-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

data "azurerm_subnet" "databricks_private" {
  name                 = "subnet-databricks-private"
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
}

data "azurerm_subnet" "databricks_public" {
  name                 = "subnet-databricks-public"
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
}

data "azurerm_subnet" "pe_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.nprd_vnet.name
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
}

# --------------------------
# NSG Modules
# --------------------------
module "databricks_private_nsg" {
  source                    = "../../../../module/azure/nsg"
  name                      = "nsg-databricks-private"
  location                  = data.azurerm_resource_group.rg_nprd.location
  resource_group_name       = data.azurerm_resource_group.rg_nprd.name
  subnet_id                 = data.azurerm_subnet.databricks_private.id
  create_subnet_association = true
  security_rules            = []
  tags                      = local.tags
}

module "databricks_public_nsg" {
  source                    = "../../../../module/azure/nsg"
  name                      = "nsg-databricks-public"
  location                  = data.azurerm_resource_group.rg_nprd.location
  resource_group_name       = data.azurerm_resource_group.rg_nprd.name
  subnet_id                 = data.azurerm_subnet.databricks_public.id
  create_subnet_association = true
  security_rules            = []
  tags                      = local.tags
}

# --------------------------
# Databricks Workspace Module
# --------------------------
module "databricks" {
  source = "../../../../module/azure/databricks"

  databricks_workspace_name             = "dbw-bg-nprod"
  resource_group_name                   = data.azurerm_resource_group.rg_nprd.name
  location                              = data.azurerm_resource_group.rg_nprd.location
  sku                                   = "premium"
  public_network_access_enabled         = true
  network_security_group_rules_required = "AllRules"

  vnet_id                    = data.azurerm_virtual_network.nprd_vnet.id
  private_subnet_name        = data.azurerm_subnet.databricks_private.name
  public_subnet_name         = data.azurerm_subnet.databricks_public.name
  private_nsg_assoc_id       = module.databricks_private_nsg.nsg_association_id
  public_nsg_assoc_id        = module.databricks_public_nsg.nsg_association_id
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.global_workspace.id
  tags                       = local.tags

  depends_on = [
    module.databricks_private_nsg,
    module.databricks_public_nsg
  ]
}

# --------------------------
# Private Endpoints for Databricks
# --------------------------
data "azurerm_private_dns_zone" "dbx" {
  provider            = azurerm.global_shared
  name                = "privatelink.azuredatabricks.net"
  resource_group_name = "rg-nprod"
}

# UI API Private Endpoint
module "dbx_private_endpoint_uiapi" {
  source              = "../../../../module/azure/private-endpoint"
  subnet_id           = data.azurerm_subnet.pe_subnet.id
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  target_resource_id  = module.databricks.workspace_id
  tags                = local.tags

  endpoints = {
    uiapi = {
      endpoint_name    = "pe-dbx-uiapi"
      connection_name  = "dbx-uiapi-connection"
      subresource_name = "databricks_ui_api"
      dns_zone_group = {
        group_name  = "dbx-uiapi-dns"
        dns_zone_id = data.azurerm_private_dns_zone.dbx.id
      }
    }
  }

  depends_on = [
    module.databricks,
    module.databricks_private_nsg,
    module.databricks_public_nsg
  ]
}

# Browser Auth Private Endpoint (depends on UI API)
module "dbx_private_endpoint_browserauth" {
  source              = "../../../../module/azure/private-endpoint"
  subnet_id           = data.azurerm_subnet.pe_subnet.id
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  target_resource_id  = module.databricks.workspace_id
  tags                = local.tags

  endpoints = {
    browserauth = {
      endpoint_name    = "pe-dbx-browser-auth"
      connection_name  = "dbx-browser-auth-connection"
      subresource_name = "browser_authentication"
      dns_zone_group = {
        group_name  = "dbx-browserauth-dns"
        dns_zone_id = data.azurerm_private_dns_zone.dbx.id
      }
    }
  }

  depends_on = [
    module.dbx_private_endpoint_uiapi
  ]
}
