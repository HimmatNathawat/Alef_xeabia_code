locals {
  tags = {
    Purpose     = "bigdata-nonprod-infrastructure"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

module "rg-nprd-bigdata" {
  source   = "../../../../module/azure/resource-group"
  name     = "rg-bg-nprod"
  location = "UAE North"
  tags     = local.tags
}