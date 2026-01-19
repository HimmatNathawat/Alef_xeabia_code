locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
    Created     = formatdate("YYYY-MM-DD", timestamp())
  }

  # DNS zones configuration for dynamic data source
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
    web         = "privatelink.web.core.windows.net"
    databricks  = "privatelink.azuredatabricks.net"
  }
}

# Non-Prod DNS Configuration
# Creates Private DNS zones in Non-Prod subscription for cross-subscription reference
# Includes ACR private DNS zone for Azure Container Registry private endpoints

# Data source for Spoke VNet (cross-subscription)
data "azurerm_virtual_network" "nprd_vnet" {
  name                = "vnet-nprd"
  resource_group_name = "rg-nprd"
  provider            = azurerm.dns_nprd
}

# Data source for Non-Prod VNet (connectivity subscription)
data "azurerm_virtual_network" "nprod_vnet" {
  name                = "vnet-nprod"
  resource_group_name = "rg-nprod"
}

# BigData VNet (for extra linking)
data "azurerm_virtual_network" "vnet_bg_nprod" {
  name                = "vnet-bg-nprod"
  resource_group_name = "rg-bg-nprod"
  provider            = azurerm.sub_bigdata
}
data "azurerm_virtual_network" "vnet_qa_nprod" {
  name                = "vnet-qa"
  resource_group_name = "rg-qa"
  provider            = azurerm.sub_qa
}

# IBDAA VNet (for extra linking)
data "azurerm_virtual_network" "vnet_ibdaa_nprod" {
  name                = "vnet-ibdaa-nprod"
  resource_group_name = "rg-ibdaa-nprod"
  provider            = azurerm.sub_ibdaa-nonprod
}

module "dns_nprod_qa" {
  source = "../../../../module/azure/dns-private-zone"

  resource_group_name = "rg-nprod"
  vnet_links = {
    qa_nprod = {
      vnet_id              = data.azurerm_virtual_network.vnet_qa_nprod.id
      link_name            = "qa-nprod"
      registration_enabled = false
    }
    nprod_qa = {
      vnet_id              = data.azurerm_virtual_network.nprod_vnet.id
      link_name            = "nprod-qa"
      registration_enabled = false
    }
  }

  tags = local.tags
}
# Invoke DNS module for Hub (Non-Prod)
module "dns_nprod_bigdata" {
  source = "../../../../module/azure/dns-private-zone"

  resource_group_name = "rg-nprod"
  vnet_links = {
    bg_nprod = {
      vnet_id              = data.azurerm_virtual_network.vnet_bg_nprod.id
      link_name            = "bg-nprod"
      registration_enabled = false
    }
    nprod_bg = {
      vnet_id              = data.azurerm_virtual_network.nprod_vnet.id
      link_name            = "nprod-bg"
      registration_enabled = false
    }
  }

  # DNS Zones Configuration
  dns_zones = {
    dfs = {
      zone_name = "privatelink.dfs.core.windows.net"
      link_name = "bigdata-nprod-dfs-dns-link"
    }
    web = {
      zone_name = "privatelink.web.core.windows.net"
      link_name = "bigdata-nprod-web-dns-link"
    }
    databricks = {
      zone_name = "privatelink.azuredatabricks.net"
      link_name = "bigdata-nprd-databricks-dns-link"
    }
  }

  tags = local.tags
}

module "dns_nprod" {
  source = "../../../../module/azure/dns-private-zone"

  resource_group_name = "rg-nprod"
  vnet_links = {
    nprd = {
      vnet_id              = data.azurerm_virtual_network.nprd_vnet.id
      link_name            = "nprd"
      registration_enabled = false
    }
    nprod = {
      vnet_id              = data.azurerm_virtual_network.nprod_vnet.id
      link_name            = "nprod"
      registration_enabled = false
    }
  }

  # DNS Zones Configuration
  dns_zones = {
    blob = {
      zone_name = "privatelink.blob.core.windows.net"
      link_name = "nprd-storage-dns-link"
    }
    file = {
      zone_name = "privatelink.file.core.windows.net"
      link_name = "nprd-file-dns-link"
    }
    table = {
      zone_name = "privatelink.table.core.windows.net"
      link_name = "nprd-table-dns-link"
    }
    queue = {
      zone_name = "privatelink.queue.core.windows.net"
      link_name = "nprd-queue-dns-link"
    }
    mysql = {
      zone_name = "privatelink.mysql.database.azure.com"
      link_name = "nprd-mysql-dns-link"
    }
    postgres = {
      zone_name = "privatelink.postgres.database.azure.com"
      link_name = "nprd-postgres-dns-link"
    }
    keyvault = {
      zone_name = "privatelink.vaultcore.azure.net"
      link_name = "nprd-keyvault-dns-link"
    }
    functionapp = {
      zone_name = "privatelink.azurewebsites.net"
      link_name = "nprd-functionapp-dns-link"
    }
    acr = {
      zone_name = "privatelink.azurecr.io"
      link_name = "nprd-acr-dns-link"
    }
    redis = {
      zone_name = "privatelink.redis.cache.windows.net"
      link_name = "nprd-redis-dns-link"
    }
  }

  tags = local.tags
}

# nprod IBDAA DNS Module...................................
module "dns_nprod_ibdaa" {
  source = "../../../../module/azure/dns-private-zone"

  resource_group_name = "rg-nprod"
  vnet_links = {
    ibdaa_nprod = {
      vnet_id              = data.azurerm_virtual_network.vnet_ibdaa_nprod.id
      link_name            = "ibdaa-nprod"
      registration_enabled = false
    }
    nprod_ibdaa = {
      vnet_id              = data.azurerm_virtual_network.nprod_vnet.id
      link_name            = "nprod-ibdaa"
      registration_enabled = false
    }
  }

  tags = local.tags
}


resource "azurerm_private_dns_zone_virtual_network_link" "mysql_link" {
  name                  = "qa-nprod-mysql-dns-link"
  resource_group_name   = "rg-nprod"
  private_dns_zone_name = "privatelink.mysql.database.azure.com"
  virtual_network_id    = data.azurerm_virtual_network.vnet_qa_nprod.id
  registration_enabled  = false
  depends_on            = [data.azurerm_virtual_network.vnet_qa_nprod]
  tags                  = local.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]

  }
}

# -------------------------------
# Existing Blob DNS zone link to BigData VNet
# -------------------------------
resource "azurerm_private_dns_zone_virtual_network_link" "blob_link" {
  name                  = "bigdata-nprod-blob-dns-link"
  resource_group_name   = "rg-nprod"
  private_dns_zone_name = "privatelink.blob.core.windows.net"
  virtual_network_id    = data.azurerm_virtual_network.vnet_bg_nprod.id
  registration_enabled  = false
  depends_on            = [data.azurerm_virtual_network.vnet_bg_nprod]
  tags                  = local.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]

  }
}

# -------------------------------
# Existing File DNS zone link to BigData VNet
# -------------------------------
resource "azurerm_private_dns_zone_virtual_network_link" "file_link" {
  name                  = "bigdata-nprod-file-dns-link"
  resource_group_name   = "rg-nprod"
  private_dns_zone_name = "privatelink.file.core.windows.net"
  virtual_network_id    = data.azurerm_virtual_network.vnet_bg_nprod.id
  registration_enabled  = false
  depends_on            = [data.azurerm_virtual_network.vnet_bg_nprod]

  # Merge standard tags with dynamic creation date
  tags = local.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]

  }
}

# -------------------------------
# Existing PostgreSQL DNS zone link to BigData VNet
# -------------------------------
resource "azurerm_private_dns_zone_virtual_network_link" "postgres_link" {
  name                  = "bigdata-nprod-postgres-dns-link"
  resource_group_name   = "rg-nprod"
  private_dns_zone_name = "privatelink.postgres.database.azure.com"
  virtual_network_id    = data.azurerm_virtual_network.vnet_bg_nprod.id
  registration_enabled  = false
  depends_on            = [data.azurerm_virtual_network.vnet_bg_nprod]
  tags                  = local.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]

  }
}

# -------------------------------
# Existing Key Vault DNS zone link to BigData VNet
# -------------------------------
resource "azurerm_private_dns_zone_virtual_network_link" "keyvault_link" {
  name                  = "bigdata-nprod-keyvault-dns-link"
  resource_group_name   = "rg-nprod"
  private_dns_zone_name = "privatelink.vaultcore.azure.net"
  virtual_network_id    = data.azurerm_virtual_network.vnet_bg_nprod.id
  registration_enabled  = false
  depends_on            = [data.azurerm_virtual_network.vnet_bg_nprod]
  tags                  = local.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]

  }
}

# -------------------------------
# Key Vault DNS zone link to QA VNet (for private Key Vault access from sub-qa)
# -------------------------------
resource "azurerm_private_dns_zone_virtual_network_link" "keyvault_link_qa" {
  name                  = "qa-nprod-keyvault-dns-link"
  resource_group_name   = "rg-nprod"
  private_dns_zone_name = "privatelink.vaultcore.azure.net"
  virtual_network_id    = data.azurerm_virtual_network.vnet_qa_nprod.id
  registration_enabled  = false
  depends_on            = [data.azurerm_virtual_network.vnet_qa_nprod]
  tags                  = local.tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# Existing MySQL DNS zone link to IBDAA VNet
resource "azurerm_private_dns_zone_virtual_network_link" "mysql_ibdaa_link" {
  name                  = "ibdaa-nprod-mysql-dns-link"
  resource_group_name   = "rg-nprod"
  private_dns_zone_name = "privatelink.mysql.database.azure.com"
  virtual_network_id    = data.azurerm_virtual_network.vnet_ibdaa_nprod.id
  registration_enabled  = false
  depends_on            = [data.azurerm_virtual_network.vnet_ibdaa_nprod]
  tags                  = local.tags
  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]

  }
}

# Link azurewebsites Private DNS zone to BigData VNet
resource "azurerm_private_dns_zone_virtual_network_link" "webapp_link_bigdata" {
  name                  = "bigdata-nprod-web-dns-link"
  resource_group_name   = "rg-nprod"
  private_dns_zone_name = "privatelink.azurewebsites.net"
  virtual_network_id    = data.azurerm_virtual_network.vnet_bg_nprod.id
  registration_enabled  = false

  depends_on = [data.azurerm_virtual_network.vnet_bg_nprod]

  tags = merge(
    local.tags,
    {
      Created = formatdate("YYYY-MM-DD", timestamp())
    }
  )

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}
