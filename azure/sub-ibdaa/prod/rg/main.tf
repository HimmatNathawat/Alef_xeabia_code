locals {
  tags = {
    Purpose     = "ibdaa-prod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

module "rg_ibdaa_prod" {
  source   = "../../../../module/azure/resource-group"
  name     = "rg-ibdaa-prod"
  location = "UAE North"
  tags     = local.tags
}