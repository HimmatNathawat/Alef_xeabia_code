#######################################
# Locals
#######################################
locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
    Created     = formatdate("YYYY-MM-DD", timestamp())
  }

  # All DNS zones required for VNets (EXTENDED)
  dns_zones = {
    blob        = "privatelink.blob.core.windows.net"
    file        = "privatelink.file.core.windows.net"
    table       = "privatelink.table.core.windows.net"
    queue       = "privatelink.queue.core.windows.net"
    mysql       = "privatelink.mysql.database.azure.com"
    postgres    = "privatelink.postgres.database.azure.com"
    keyvault    = "privatelink.vaultcore.azure.net"
    functionapp = "privatelink.azurewebsites.net"
    acr         = "privatelink.azurecr.io"
    redis       = "privatelink.redis.cache.windows.net"
    dfs         = "privatelink.dfs.core.windows.net"
    eventhub    = "privatelink.servicebus.windows.net"
    web         = "privatelink.web.core.windows.net"
    databricks  = "privatelink.azuredatabricks.net"
    synapse     = "privatelink.sql.azuresynapse.net"
    webapp      = "privatelink.azurewebsites.net"
  }
}

#######################################
# Data Sources - Fetch existing VNets
#######################################
data "azurerm_virtual_network" "prod_vnet" {
  name                = "vnet-prod"
  resource_group_name = "rg-prod"
  provider            = azurerm.dns_prod
}

data "azurerm_virtual_network" "vnet_ibdaa_prod" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = "rg-ibdaa-prod"
  provider            = azurerm.sub_ibdaa
}

data "azurerm_virtual_network" "vnet_gcc_prod" {
  name                = "vnet-gcc"
  resource_group_name = "rg-gcc"
  provider            = azurerm.sub_gcc
}

data "azurerm_virtual_network" "vnet_qa_prod" {
  name                = "vnet-qa"
  resource_group_name = "rg-qa"
  provider            = azurerm.sub_qa
}

data "azurerm_virtual_network" "vnet_devops_prod" {
  name                = "vnet-devops"
  resource_group_name = "rg-devops"
  provider            = azurerm.sub_devops
}

data "azurerm_virtual_network" "vnet_bigdata_prod" {
  name                = "vnet-bg-prod"
  resource_group_name = "rg-bg-prod"
  provider            = azurerm.sub_bigdata
}

#######################################
# DNS Private Zone Module for GCC
#######################################
module "dns_gcc" {
  source = "../../../../module/azure/dns-private-zone"

  resource_group_name = "rg-prod"

  vnet_links = {
    gcc = {
      vnet_id              = data.azurerm_virtual_network.vnet_gcc_prod.id
      link_name            = "gcc-prod"
      registration_enabled = false
    }
    nprod = {
      vnet_id              = data.azurerm_virtual_network.prod_vnet.id
      link_name            = "prod-gcc"
      registration_enabled = false
    }
  }

  dns_zones = {
    blob        = { zone_name = local.dns_zones.blob, link_name = "prod-storage-dns-link" }
    file        = { zone_name = local.dns_zones.file, link_name = "prod-file-dns-link" }
    table       = { zone_name = local.dns_zones.table, link_name = "prod-table-dns-link" }
    queue       = { zone_name = local.dns_zones.queue, link_name = "prod-queue-dns-link" }
    mysql       = { zone_name = local.dns_zones.mysql, link_name = "prod-mysql-dns-link" }
    postgres    = { zone_name = local.dns_zones.postgres, link_name = "prod-postgres-dns-link" }
    keyvault    = { zone_name = local.dns_zones.keyvault, link_name = "prod-keyvault-dns-link" }
    functionapp = { zone_name = local.dns_zones.functionapp, link_name = "prod-functionapp-dns-link" }
    acr         = { zone_name = local.dns_zones.acr, link_name = "prod-acr-dns-link" }
    redis       = { zone_name = local.dns_zones.redis, link_name = "prod-redis-dns-link" }
    dfs         = { zone_name = local.dns_zones.dfs, link_name = "prod-dfs-dns-link" }
    eventhub    = { zone_name = local.dns_zones.eventhub, link_name = "prod-eventhub-dns-link" }
  }
  tags = local.tags
}

#######################################
# DNS Private Zone Module for IBDAA
#######################################
module "dns_ibdaa" {
  source = "../../../../module/azure/dns-private-zone"

  resource_group_name = "rg-prod"

  vnet_links = {
    ibdaa = {
      vnet_id              = data.azurerm_virtual_network.vnet_ibdaa_prod.id
      link_name            = "ibdaa-prod"
      registration_enabled = false
    }
    nprod = {
      vnet_id              = data.azurerm_virtual_network.prod_vnet.id
      link_name            = "prod-ibdaa"
      registration_enabled = false
    }
  }
  tags = local.tags
}

#######################################
# DNS Private Zone Module for DevOps
#######################################
module "dns_devops" {
  source = "../../../../module/azure/dns-private-zone"

  resource_group_name = "rg-prod"

  vnet_links = {
    ibdaa = {
      vnet_id              = data.azurerm_virtual_network.vnet_devops_prod.id
      link_name            = "devops-prod"
      registration_enabled = false
    }
    nprod = {
      vnet_id              = data.azurerm_virtual_network.prod_vnet.id
      link_name            = "prod-devops"
      registration_enabled = false
    }
  }
  tags = local.tags
}

#######################################
# DNS Private Zone Module for BigData (baseline)
#######################################
module "dns_bigdata_prod" {
  source = "../../../../module/azure/dns-private-zone"

  resource_group_name = "rg-prod"

  vnet_links = {
    bigdata = {
      vnet_id              = data.azurerm_virtual_network.vnet_bigdata_prod.id
      link_name            = "bigdata-prod"
      registration_enabled = false
    }
    nprd = {
      vnet_id              = data.azurerm_virtual_network.prod_vnet.id
      link_name            = "prod-bigdata"
      registration_enabled = false
    }
  }
  tags = local.tags
}

#######################################
# DNS Private Zone Module for QA
#######################################
module "dns_qa" {
  source = "../../../../module/azure/dns-private-zone"

  resource_group_name = "rg-prod"

  vnet_links = {
    qa = {
      vnet_id              = data.azurerm_virtual_network.vnet_qa_prod.id
      link_name            = "qa-prod"
      registration_enabled = false
    }
    nprd = {
      vnet_id              = data.azurerm_virtual_network.prod_vnet.id
      link_name            = "prod-qa"
      registration_enabled = false
    }
  }

  tags = local.tags
}

#######################################
# DNS Private Zones to Create for BigData
#######################################
module "dns_prod_bigdata_extensions" {
  source = "../../../../module/azure/dns-private-zone"

  resource_group_name = "rg-prod"

  vnet_links = {
    bg_prod = {
      vnet_id              = data.azurerm_virtual_network.vnet_bigdata_prod.id
      link_name            = "bg-prod"
      registration_enabled = false
    }
    prod_bg = {
      vnet_id              = data.azurerm_virtual_network.prod_vnet.id
      link_name            = "prod-bg"
      registration_enabled = false
    }
  }

  dns_zones = {
    databricks = {
      zone_name = local.dns_zones.databricks
      link_name = "bigdata-prod-databricks-dns-link"
    }
    synapse = {
      zone_name = local.dns_zones.synapse
      link_name = "bigdata-prod-synapse-dns-link"
    }
    # webapp = {
    #   zone_name = local.dns_zones.webapp
    #   link_name = "bigdata-prod-webapp-dns-link"
    # }
    # dfs = {
    #   zone_name = local.dns_zones.dfs
    #   link_name = "bigdata-prod-dfs-dns-link"
    # }
    web = {
      zone_name = local.dns_zones.web
      link_name = "bigdata-prod-web-dns-link"
    }
  }

  tags = local.tags
}

#######################################
# Additional DNS Zone Links for BigData
#######################################
locals {
  additional_dns_links_bigdata = {
    blob = {
      name      = "bigdata-prod-blob-dns-link"
      zone_name = local.dns_zones.blob
      vnet_id   = data.azurerm_virtual_network.vnet_bigdata_prod.id
    }
    file = {
      name      = "bigdata-prod-file-dns-link"
      zone_name = local.dns_zones.file
      vnet_id   = data.azurerm_virtual_network.vnet_bigdata_prod.id
    }
    postgres = {
      name      = "bigdata-prod-postgres-dns-link"
      zone_name = local.dns_zones.postgres
      vnet_id   = data.azurerm_virtual_network.vnet_bigdata_prod.id
    }
    keyvault = {
      name      = "bigdata-prod-keyvault-dns-link"
      zone_name = local.dns_zones.keyvault
      vnet_id   = data.azurerm_virtual_network.vnet_bigdata_prod.id
    }
    webapp = {
      name      = "bigdata-prod-webapp-dns-link"
      zone_name = local.dns_zones.webapp
      vnet_id   = data.azurerm_virtual_network.vnet_bigdata_prod.id
    }
    dfs = {
      name      = "bigdata-prod-dfs-dns-link"
      zone_name = local.dns_zones.dfs
      vnet_id   = data.azurerm_virtual_network.vnet_bigdata_prod.id
    }
  }
}

#######################################
# Manual Existing Links (IBDAA / QA / DevOps)
#######################################
resource "azurerm_private_dns_zone_virtual_network_link" "eventhub_link" {
  name                  = "ibdaa-prod-eventhub-dns-link"
  resource_group_name   = "rg-prod"
  private_dns_zone_name = local.dns_zones.eventhub
  virtual_network_id    = data.azurerm_virtual_network.vnet_ibdaa_prod.id
  registration_enabled  = false
  tags                  = local.tags
  lifecycle {
    ignore_changes = [
      tags["Created"]
    ]
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "mysql_ibdaa_prod_link" {
  name                  = "ibdaa-prod-mysql-dns-link"
  resource_group_name   = "rg-prod"
  private_dns_zone_name = local.dns_zones.mysql
  virtual_network_id    = data.azurerm_virtual_network.vnet_ibdaa_prod.id
  registration_enabled  = false
  tags                  = local.tags
  lifecycle {
    ignore_changes = [
      tags["Created"]
    ]
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "redis_ibdaa_prod_link" {
  name                  = "ibdaa-prod-redis-dns-link"
  resource_group_name   = "rg-prod"
  private_dns_zone_name = local.dns_zones.redis
  virtual_network_id    = data.azurerm_virtual_network.vnet_ibdaa_prod.id
  registration_enabled  = false
  tags                  = local.tags
  lifecycle {
    ignore_changes = [
      tags["Created"]
    ]
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "acr_ibdaa_prod_link" {
  name                  = "ibdaa-prod-acr-dns-link"
  resource_group_name   = "rg-prod"
  private_dns_zone_name = local.dns_zones.acr
  virtual_network_id    = data.azurerm_virtual_network.vnet_ibdaa_prod.id
  registration_enabled  = false
  tags                  = local.tags
  lifecycle {
    ignore_changes = [
      tags["Created"]
    ]
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "kv_ibdaa_prod_link" {
  name                  = "vnet-ibdaprod"
  resource_group_name   = "rg-prod"
  private_dns_zone_name = local.dns_zones.keyvault
  virtual_network_id    = data.azurerm_virtual_network.vnet_ibdaa_prod.id
  registration_enabled  = false
  tags                  = local.tags
  lifecycle {
    ignore_changes = [
      tags["Created"]
    ]
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "acr_qa_prod_link" {
  name                  = "qa"
  resource_group_name   = "rg-prod"
  private_dns_zone_name = local.dns_zones.acr
  virtual_network_id    = data.azurerm_virtual_network.vnet_qa_prod.id
  registration_enabled  = false
  tags                  = local.tags
  lifecycle {
    ignore_changes = [
      tags["Created"]
    ]
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "kv_devops_prod_link" {
  name                  = "prod-kv-dns-link-devops"
  resource_group_name   = "rg-prod"
  private_dns_zone_name = local.dns_zones.keyvault
  virtual_network_id    = data.azurerm_virtual_network.vnet_devops_prod.id
  registration_enabled  = false
  tags                  = local.tags
  lifecycle {
    ignore_changes = [
      tags["Created"]
    ]
  }
}

resource "azurerm_private_dns_zone_virtual_network_link" "bigdata_links" {
  for_each = local.additional_dns_links_bigdata

  name                  = each.value.name
  resource_group_name   = "rg-prod"
  private_dns_zone_name = each.value.zone_name
  virtual_network_id    = each.value.vnet_id
  registration_enabled  = false
  tags                  = local.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes = [
      tags["Created"]
    ]
  }
}
