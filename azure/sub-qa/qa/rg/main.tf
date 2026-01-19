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
    Cost_Center  = "QA001"
  }
}


module "rg-qa" {
  source   = "../../../../module/azure/resource-group"
  name     = "rg-qa"
  location = "UAE North"
  tags     = local.tags
}

