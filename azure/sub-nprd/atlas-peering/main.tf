# MongoDB Atlas VNet Peering Configuration
# Based on: https://github.com/mongodb/terraform-provider-mongodbatlas/tree/v2.0.0/examples/mongodbatlas_network_peering/azure

# Data sources for existing Azure resources
data "azurerm_resource_group" "rg" {
  name = "rg-nprd"
}

data "azurerm_virtual_network" "vnet" {
  name                = "vnet-nprd"
  resource_group_name = data.azurerm_resource_group.rg.name
}

# MongoDB Atlas VNet Peering Module
module "mongodb_atlas_vnet_peering" {
  source = "../../../module/azure/mongodb-atlas-vnet-peering"

  # MongoDB Atlas Configuration (creating new container)
  atlas_project_name = "NPRD"  # Replace with actual Atlas Project Name (not ID)
  atlas_container_id = "placeholder"  # Will be created by the module
  atlas_org_id       = "62430c9f1e87262860049760"  # Your Atlas Organization ID
  atlas_cidr_block   = "10.150.0.0/24"  # Your Atlas CIDR block
  
  # Container Creation (creating new container)
  create_network_container = true  # Creating a new container

  # Azure Configuration
  azure_tenant_id          = "97c32ec2-864a-4712-8005-5b73ff0a8934"  # Replace with actual Azure Tenant ID
  azure_subscription_id    = "9ce8b08d-fae4-485e-a373-51ffe82ee68a"  # Replace with actual Azure Subscription ID
  azure_resource_group_name = data.azurerm_resource_group.rg.name
  azure_vnet_name          = data.azurerm_virtual_network.vnet.name

  # Service Principal Configuration
  application_id = "e90a1407-55c3-432d-9cb1-3638900a9d22"
  create_service_principal = true

  # Tags
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}
