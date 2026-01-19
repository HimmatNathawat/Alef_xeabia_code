 
# Local Variables: Common tags for all resources 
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
 
 
# Data Sources: Fetch existing Resource Group, VNet, and Subnet
 
data "azurerm_resource_group" "qa_rg" {
  name = "rg-qa"
}
 
# Fetch existing Virtual Network to attach private endpoints
data "azurerm_virtual_network" "qa_vnet" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.qa_rg.name
}
 
# Fetch existing Subnet where the Private Endpoint will be created
data "azurerm_subnet" "qa_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.qa_vnet.name
  resource_group_name  = data.azurerm_resource_group.qa_rg.name
}
 
 
# Private DNS Zone (Data Reference)
data "azurerm_private_dns_zone" "hub_servicebus_zone" {
  name                = "privatelink.servicebus.windows.net"
  resource_group_name = "rg-nprod" # DNS Zone resides in HUB resource group
  provider            = azurerm.dns_nprod
 
}
 
# Service Bus Module
# ------------------------------------------------------------
module "servicebus" {
  source = "../../../../module/azure/servicebus"
 
  location            = data.azurerm_resource_group.qa_rg.location
  resource_group_name = data.azurerm_resource_group.qa_rg.name
 
  # Names for Service Bus components
  servicebus_namespace_name = "servicebus-ns-qa"
  sku                       = "Premium"                   # SKU type: Basic/Standard/Premium
  capacity                  = 1                          # Messaging Units for Premium SKU (1, 2, 4, 8, 16)
  premium_partitions        = 1                          # Partitions for Premium SKU (1, 2, or 4)
  queue_name                = "servicebus-queue-qa"         # Queue for messaging
  topic_name                = "servicebus-topic-qa"       # Topic for pub-sub
  subscription_name         = "servicebus-sub-qa"        # Subscription to the topic
 
  tags = local.tags # Apply common tags
}
 
 
# Private Endpoint Module
# ------------------------------------------------------------
 
module "pe-servicebus-alef-qa-ns" {
  source = "../../../../module/azure/private-endpoint"
 
  # Location and RG for the Private Endpoint
  location            = data.azurerm_resource_group.qa_rg.location
  resource_group_name = data.azurerm_resource_group.qa_rg.name
 
  # Subnet where PE will be created
  subnet_id = data.azurerm_subnet.qa_subnet.id
 
  # Link PE with the target Service Bus namespace
  target_resource_id = module.servicebus.namespace_id
 
  # Endpoint configuration block
  endpoints = {
    servicebus-pe = {
      endpoint_name    = "pe-servicebus-qa"      
      connection_name  = "pe-conn-servicebus-qa"
      subresource_name = "namespace"                    
 
      # Attach DNS zone for private link resolution
      dns_zone_group = {
        group_name  = "servicebus-dns-zone-group-qa"                      
        dns_zone_id = data.azurerm_private_dns_zone.hub_servicebus_zone.id
      }
    }
  }
 
  # Apply tagging for governance and cost management
  tags = local.tags
}
 
 