
# Local Variables – Common Tags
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

# Data Sources – Fetch Existing Azure Resources

# Retrieve ibdaa-prod Resource Group information
data "azurerm_resource_group" "ibdaa_prod_rg" {
  name = "rg-ibdaa-prod"
}

# Retrieve the existing Virtual Network in ibdaa_prod environment
data "azurerm_virtual_network" "ibdaa_prod_vnet" {
  name                = "vnet-ibdaa-prod"
  resource_group_name = data.azurerm_resource_group.ibdaa_prod_rg.name
}

# Retrieve the existing Subnet inside the ibdaa_prod Virtual Network
data "azurerm_subnet" "ibdaa_prod_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.ibdaa_prod_vnet.name
  resource_group_name  = data.azurerm_resource_group.ibdaa_prod_rg.name
}


# Private DNS Zone (Data Reference)

data "azurerm_private_dns_zone" "eventhub_zone" {
  name                = "privatelink.servicebus.windows.net"
  resource_group_name = "rg-prod" # DNS Zone resides in HUB resource group
  provider            = azurerm.dns_prod
}



# Event Hub Module – Creates Namespace, EventHub, and Consumer Group

module "eventhub" {
  source = "../../../../module/azure/eventhub"

  # Resource deployment configuration
  location            = data.azurerm_resource_group.ibdaa_prod_rg.location
  resource_group_name = data.azurerm_resource_group.ibdaa_prod_rg.name

  # Event Hub components naming convention
  namespace_name      = "eh-ns-ibdaa-prod"
  eventhub_name       = "eh-events-ibdaa-prod"
  consumer_group_name = "consumer-group-ibdaa-prod"

  # Networking details for VNet integration
  vnet_link_resource_group_name = data.azurerm_resource_group.ibdaa_prod_rg.name
  vnet_subnet_id                = data.azurerm_subnet.ibdaa_prod_subnet.id
  vnet_id                       = data.azurerm_virtual_network.ibdaa_prod_vnet.id

  # Apply standard and policy-compliant tags
  tags = local.tags
}


# Private Endpoint Module – Secure Private Access to Event Hub Namespace

module "pe-alef-assignments-ibdaa_prod-transfer-poc" {
  source = "../../../../module/azure/private-endpoint"

  # Private endpoint will be deployed in ibdaa_prod environment
  location            = data.azurerm_resource_group.ibdaa_prod_rg.location
  resource_group_name = data.azurerm_resource_group.ibdaa_prod_rg.name

  # Subnet where the private endpoint will reside
  subnet_id = data.azurerm_subnet.ibdaa_prod_subnet.id

  # The Event Hub namespace is the target for the private endpoint
  target_resource_id = module.eventhub.eventhub_namespace_id

  # Define endpoint configuration (Event Hub namespace)
  endpoints = {
    eventhub-pe = {
      endpoint_name    = "pe-eh-ns-ibdaa-prod"
      connection_name  = "pe-conn-eh-ibdaa-prod"
      subresource_name = "namespace" # Required subresource for Event Hub / Service Bus

      # Link the private endpoint with the DNS zone for name resolution
      dns_zone_group = {
        group_name  = "eh-zone-group-ibdaa-prod"
        dns_zone_id = data.azurerm_private_dns_zone.eventhub_zone.id
      }
    }
  }

  # Apply standard tags to private endpoint resources
  tags = local.tags
}
