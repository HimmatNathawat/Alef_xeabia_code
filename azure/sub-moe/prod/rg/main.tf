locals {
  tags = {
    Purpose     = "moe-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

module "rg-moe" {
  source   = "../../../../module/azure/resource-group"
  name     = "rg-moe"
  location = "UAE North"
  tags     = local.tags
}