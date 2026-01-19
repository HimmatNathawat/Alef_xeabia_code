# -------------------------------------------------------------------
# 🔹 Common Tags
# -------------------------------------------------------------------
locals {
  common_tags = {
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
  }

  # -------------------------------------------------------------------
  # 🔹 Dynamic Storage Accounts (Add more here later)
  # -------------------------------------------------------------------
  storage_accounts = {
    salogbgprod = {
      name    = "salogbgprod"
      purpose = "Log Storage"
      bia     = "Low"

      containers = [
        "vnet-bg-prod-flow-logs"
      ]

      private_endpoints = {
        blob = {
          subresource   = "blob"
          endpoint_name = "pe-salogbgprod-blob"
          conn_name     = "pe-salogbgprod-blob-connection"
          dns_zone_id   = data.azurerm_private_dns_zone.nprod_hub_blob_zone.id
        }
        file = {
          subresource   = "file"
          endpoint_name = "pe-salogbgprod-file"
          conn_name     = "pe-salogbgprod-file-connection"
          dns_zone_id   = data.azurerm_private_dns_zone.nprod_hub_file_zone.id
        }
      }
    }

    # -------------------------------------------------------------
    # Add future storage accounts below (example structure)
    # prodlogs2 = {
    #   name       = "saprodlogs2"
    #   purpose    = "App Logs"
    #   bia        = "Medium"
    #   containers = ["audit-logs", "metrics"]
    #
    #   private_endpoints = {
    #     blob = {
    #       subresource   = "blob"
    #       endpoint_name = "pe-saprodlogs2-blob"
    #       conn_name     = "pe-saprodlogs2-blob-connection"
    #       dns_zone_id   = data.azurerm_private_dns_zone.nprod_hub_blob_zone.id
    #     }
    #   }
    # }
  }
}
# -------------------------------------------------------------------
# 🔹 Data Sources
# -------------------------------------------------------------------
data "azurerm_resource_group" "prod_rg" {
  name = "rg-bg-prod"
}

data "azurerm_virtual_network" "prod_vnet" {
  name                = "vnet-bg-prod"
  resource_group_name = data.azurerm_resource_group.prod_rg.name
}

data "azurerm_subnet" "prod_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.prod_vnet.name
  resource_group_name  = data.azurerm_resource_group.prod_rg.name
}

# 🔹 Cross-subscription DNS zones
data "azurerm_private_dns_zone" "nprod_hub_blob_zone" {
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.global_shared
}

data "azurerm_private_dns_zone" "nprod_hub_file_zone" {
  name                = "privatelink.file.core.windows.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.global_shared
}

# -------------------------------------------------------------------
# 🔹 Dynamic Storage Accounts Deployment
# -------------------------------------------------------------------
module "storage_accounts" {
  source = "../../../../module/azure/storage-account"

  for_each = local.storage_accounts

  cors_allowed_headers    = ["*"]
  cors_allowed_methods    = ["DELETE", "GET", "HEAD", "MERGE", "POST", "OPTIONS", "PUT"]
  cors_allowed_origins    = ["*"]
  cors_exposed_headers    = ["*"]
  cors_max_age_in_seconds = 200

  # Basic configuration
  storage_account_name     = each.value.name
  resource_group_name      = data.azurerm_resource_group.prod_rg.name
  location                 = data.azurerm_resource_group.prod_rg.location
  account_tier             = "Standard"
  account_replication_type = "GRS"
  account_kind             = "StorageV2"

  # Security
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  public_network_access_enabled   = false
  sftp_enabled                    = false

  # Blob configuration
  versioning_enabled              = true
  change_feed_enabled             = true
  change_feed_retention_days      = 30
  delete_retention_days           = 30
  container_delete_retention_days = 7
  container_access_type           = "private"
  container_names                 = each.value.containers

  # Private Endpoint config
  create_private_endpoint = true
  subnet_id               = data.azurerm_subnet.prod_subnet.id

  private_endpoints = {
    for pe_name, pe in each.value.private_endpoints :
    pe_name => {
      endpoint_name    = pe.endpoint_name
      connection_name  = pe.conn_name
      subresource_name = pe.subresource
      dns_zone_group = {
        group_name  = "${pe.endpoint_name}-dzg"
        dns_zone_id = pe.dns_zone_id
      }
    }
  }

  tags = merge(
    local.common_tags,
    {
      Purpose = each.value.purpose
      BIA     = each.value.bia
    }
  )
}
