
# Local Variables – Common Tags
locals {
  tags = {
    Purpose     = "qa-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "QA"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

# Data Sources – Fetch Existing Azure Resources

# Retrieve QA Resource Group information
data "azurerm_resource_group" "qa_rg" {
  name = "rg-qa"
}

# Retrieve the existing Virtual Network in QA environment
data "azurerm_virtual_network" "qa_vnet" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.qa_rg.name
}

# Retrieve the existing Subnet inside the QA Virtual Network
data "azurerm_subnet" "qa_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.qa_vnet.name
  resource_group_name  = data.azurerm_resource_group.qa_rg.name
}


# Private DNS Zone (Data Reference)

data "azurerm_private_dns_zone" "eventhub_zone" {
  name                = "privatelink.servicebus.windows.net"
  resource_group_name = "rg-nprod" # DNS Zone resides in HUB resource group
  provider            = azurerm.dns_nprod
}



# Event Hub Module – Creates Namespace, EventHub, and Consumer Group

module "eventhub" {
  source = "../../../../module/azure/eventhub"

  # Resource deployment configuration
  location            = data.azurerm_resource_group.qa_rg.location
  resource_group_name = data.azurerm_resource_group.qa_rg.name

  # Event Hub components naming convention
  namespace_name      = "eh-ns-qa"
  eventhub_name       = "eh-events-qa"
  consumer_group_name = "consumer-group-qa"

  # Networking details for VNet integration
  vnet_link_resource_group_name = data.azurerm_resource_group.qa_rg.name
  vnet_subnet_id                = data.azurerm_subnet.qa_subnet.id
  vnet_id                       = data.azurerm_virtual_network.qa_vnet.id

  # Apply standard and policy-compliant tags
  tags = local.tags
}


# Private Endpoint Module – Secure Private Access to Event Hub Namespace

module "pe-alef-assignments-qa-transfer-poc" {
  source = "../../../../module/azure/private-endpoint"

  # Private endpoint will be deployed in QA environment
  location            = data.azurerm_resource_group.qa_rg.location
  resource_group_name = data.azurerm_resource_group.qa_rg.name

  # Subnet where the private endpoint will reside
  subnet_id = data.azurerm_subnet.qa_subnet.id

  # The Event Hub namespace is the target for the private endpoint
  target_resource_id = module.eventhub.eventhub_namespace_id

  # Define endpoint configuration (Event Hub namespace)
  endpoints = {
    eventhub-pe = {
      endpoint_name    = "pe-eh-ns-qa"
      connection_name  = "pe-conn-eh-qa"
      subresource_name = "namespace" # Required subresource for Event Hub / Service Bus

      # Link the private endpoint with the DNS zone for name resolution
      dns_zone_group = {
        group_name  = "eh-zone-group-qa"
        dns_zone_id = data.azurerm_private_dns_zone.eventhub_zone.id
      }
    }
  }

  # Apply standard tags to private endpoint resources
  tags = local.tags
}
