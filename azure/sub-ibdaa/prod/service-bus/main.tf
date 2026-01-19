
# Local Variables: Common tags for all resources

locals {
  tags = {
    Purpose     = "ibdaa-prod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "prod"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}


# Data Sources: Fetch existing Resource Group, VNet, and Subnet

data "azurerm_resource_group" "ibdaa_prod_rg" {
  name = "rg-ibdaa-prod"
}

# Fetch existing Virtual Network to attach private endpoints
data "azurerm_virtual_network" "ibdaa_prod_vnet" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = data.azurerm_resource_group.ibdaa_prod_rg.name
}

# Fetch existing Subnet where the Private Endpoint will be created
data "azurerm_subnet" "ibdaa_prod_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.ibdaa_prod_vnet.name
  resource_group_name  = data.azurerm_resource_group.ibdaa_prod_rg.name
}


# Private DNS Zone (Data Reference)
data "azurerm_private_dns_zone" "hub_servicebus_zone" {
  name                = "privatelink.servicebus.windows.net"
  resource_group_name = "rg-prod" # DNS Zone resides in HUB resource group
  provider            = azurerm.dns_prod

}

# Service Bus Module
# ------------------------------------------------------------
module "servicebus" {
  source = "../../../../module/azure/servicebus"

  location            = data.azurerm_resource_group.ibdaa_prod_rg.location
  resource_group_name = data.azurerm_resource_group.ibdaa_prod_rg.name

  # Names for Service Bus components
  servicebus_namespace_name = "servicebus-ns-ibdaa-prod"
  sku                       = "Premium"                     # SKU type: Basic/Standard/Premium
  queue_name                = "servicebus-queue-ibdaa-prod" # Queue for messaging
  topic_name                = "servicebus-topic-ibdaa-prod" # Topic for pub-sub
  subscription_name         = "servicebus-sub-ibdaa-prod"   # Subscription to the topic
  capacity                  = 1
  premium_partitions        = 1

  tags = local.tags # Apply common tags
}


# Private Endpoint Module
## ------------------------------------------------------------

module "pe-servicebus-alef-ibdaa-prod-ns" {
  source = "../../../../module/azure/private-endpoint"

  # Location and RG for the Private Endpoint
  location            = data.azurerm_resource_group.ibdaa_prod_rg.location
  resource_group_name = data.azurerm_resource_group.ibdaa_prod_rg.name

  # Subnet where PE will be created
  subnet_id = data.azurerm_subnet.ibdaa_prod_subnet.id

  # Link PE with the target Service Bus namespace
  target_resource_id = module.servicebus.namespace_id

  # Endpoint configuration block
  endpoints = {
    servicebus-pe = {
      endpoint_name    = "pe-servicebus-ibdaa-prod"
      connection_name  = "pe-conn-servicebus-ibdaa-prod"
      subresource_name = "namespace"

      # Attach DNS zone for private link resolution
      dns_zone_group = {
        group_name  = "servicebus-dns-zone-group-ibdaa-prod"
        dns_zone_id = data.azurerm_private_dns_zone.hub_servicebus_zone.id
      }
    }
  }

  # Apply tagging for governance and cost management
  tags = local.tags
}
