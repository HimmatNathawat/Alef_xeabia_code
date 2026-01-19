locals {
  tags = {
    Purpose     = "rg-ibdaa-nprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

module "rg_ibdaa_nprod" {
  source   = "../../../../module/azure/resource-group"
  name     = "rg-ibdaa-nprod"
  location = "UAE North"
  tags     = local.tags
}