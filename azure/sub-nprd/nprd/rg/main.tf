locals {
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

module "rg-nprd" {
  source   = "../../../../module/azure/resource-group"
  name     = "rg-nprd"
  location = "UAE North"
  tags = local.tags
}
