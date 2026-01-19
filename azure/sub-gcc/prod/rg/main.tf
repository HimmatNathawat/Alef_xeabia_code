locals {
  tags = {
    Purpose     = "gcc-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

module "rg_gcc" {
  source   = "../../../../module/azure/resource-group"
  name     = "rg-gcc"
  location = "UAE North"
  tags     = local.tags
} 