# Data sources for existing resources

# Resource Group
data "azurerm_resource_group" "rg_devops" {
  name = "rg-devops"
}

# Subnet for private endpoints
data "azurerm_subnet" "devops_subnet" {
  name                 = "subnet-iaas"
  virtual_network_name = "vnet-devops"
  resource_group_name  = "rg-devops"
}

# Private DNS Zones from global-shared
data "azurerm_private_dns_zone" "devops_hub_blob_zone" {
  provider            = azurerm.global_shared
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-nprod"
}

data "azurerm_private_dns_zone" "devops_hub_file_zone" {
  provider            = azurerm.global_shared
  name                = "privatelink.file.core.windows.net"
  resource_group_name = "rg-nprod"
}

