# MongoDB Atlas VNet Peering Configuration
# Based on: https://github.com/mongodb/terraform-provider-mongodbatlas/tree/v2.0.0/examples/mongodbatlas_network_peering/azure

# Data sources for existing Azure resources
data "azurerm_resource_group" "rg" {
  name = "rg-gcc"
}

data "azurerm_virtual_network" "vnet" {
  name                = "vnet-gcc"
  resource_group_name = data.azurerm_resource_group.rg.name
}


# MongoDB Atlas VNet Peering Module
module "mongodb_atlas_vnet_peering_shared" {
  source = "../../../module/azure/mongodb-atlas-vnet-peering"

  # MongoDB Atlas Configuration (creating new container)
  atlas_project_name = "SHARED"                     # Atlas project name
  atlas_container_id = "placeholder"              # Container ID will be created by the module
  atlas_org_id       = "6151a782d7ce1178bb2567b9" # MongoDB Atlas organization ID
  atlas_cidr_block   = "10.150.7.0/24"            # Your Atlas CIDR block

  # Container Creation (creating new container)
  create_network_container = true # Creating a new container

  # Azure Configuration
  azure_tenant_id           = "97c32ec2-864a-4712-8005-5b73ff0a8934" ## Alef production tenant ID
  azure_subscription_id     = "c36fdff5-3012-4e41-bf8a-373f8840e1eb" # GCC Atlas peering subscription
  azure_resource_group_name = data.azurerm_resource_group.rg.name
  azure_vnet_name           = data.azurerm_virtual_network.vnet.name

  # Service Principal Configuration
  application_id = "e90a1407-55c3-432d-9cb1-3638900a9d22"

  # Tags
  tags = {
    Purpose     = "production-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

# MongoDB Atlas VNet Peering Module
module "mongodb_atlas_vnet_peering_demo" {
  source = "../../../module/azure/mongodb-atlas-vnet-peering"

  # MongoDB Atlas Configuration (creating new container)
  atlas_project_name = "DEMO"                     # Atlas project name
  atlas_container_id = "placeholder"              # Container ID will be created by the module
  atlas_org_id       = "6151a782d7ce1178bb2567b9" # MongoDB Atlas organization ID
  atlas_cidr_block   = "10.150.5.0/24"            # Your Atlas CIDR block

  # Container Creation (creating new container)
  create_network_container = true # Creating a new container

  # Azure Configuration
  azure_tenant_id           = "97c32ec2-864a-4712-8005-5b73ff0a8934" ## Alef production tenant ID
  azure_subscription_id     = "c36fdff5-3012-4e41-bf8a-373f8840e1eb" # GCC Atlas peering subscription
  azure_resource_group_name = data.azurerm_resource_group.rg.name
  azure_vnet_name           = data.azurerm_virtual_network.vnet.name

  # Service Principal Configuration
  application_id = "e90a1407-55c3-432d-9cb1-3638900a9d22"

  # Tags
  tags = {
    Purpose     = "production-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

#MongoDB Atlas VNet Peering Module
module "mongodb_atlas_vnet_peering_schools" {
  source = "../../../module/azure/mongodb-atlas-vnet-peering"

  # MongoDB Atlas Configuration (creating new container)
  atlas_project_name = "SCHOOLS"                  # Atlas project name
  atlas_container_id = "placeholder"               # Container ID will be created by the module
  atlas_org_id       = "6151a782d7ce1178bb2567b9" # MongoDB Atlas organization ID
  atlas_cidr_block   = "10.150.4.0/24"            # Your Atlas CIDR block

  # Container Creation (creating new container)
  create_network_container = true # Creating a new container

  # Azure Configuration
  azure_tenant_id           = "97c32ec2-864a-4712-8005-5b73ff0a8934" # Alef production tenant ID
  azure_subscription_id     = "c36fdff5-3012-4e41-bf8a-373f8840e1eb" # GCC Atlas peering subscription
  azure_resource_group_name = data.azurerm_resource_group.rg.name
  azure_vnet_name           = data.azurerm_virtual_network.vnet.name

  # Service Principal Configuration
  application_id = "e90a1407-55c3-432d-9cb1-3638900a9d22"

  # Tags
  tags = {
    Purpose     = "production-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}