locals {
  tags = {
    Purpose     = "bigdata-prod-infrastructure"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

module "rg-prod-bigdata" {
  source   = "../../../../module/azure/resource-group"
  name     = "rg-bg-prod"
  location = "UAE North"
  tags     = local.tags
}