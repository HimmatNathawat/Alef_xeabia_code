locals {
  tags = {
    Purpose     = "fabric-bigdata-nonprod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

data "azurerm_resource_group" "rg_nprd" {
  name = "rg-bg-nprod"
}

module "fabric_capacity" {
  source = "../../../../module/azure/fabric-capacity"

  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
  location             = data.azurerm_resource_group.rg_nprd.location
  deployment_name      = "fabric-bg-nprod-deployment"
  deployment_mode      = "Incremental"
  template_schema      = "https://schema.management.azure.com/schemas/2019-04-01/deploymentTemplate.json#"
  content_version      = "1.0.0.0"
  resource_type        = "Microsoft.Fabric/capacities"
  api_version          = "2023-11-01"
  fabric_capacity_name = "fabricbgnprod"
  sku_name             = "F8"
  sku_tier             = "Fabric"
  admin_emails = [
    "rahul.nandi@alefeducation.com",
    "jyotsna@alefeducation.com",
    "prasun.palchowdhury@alefeducation.com",
    "fahim@alefeducation.com",
    "ramana.satyavolu@alefeducation.com",
    "aishwarya.deshmukh@alefeducation.com"
  ]
  tags = local.tags
}
#testing