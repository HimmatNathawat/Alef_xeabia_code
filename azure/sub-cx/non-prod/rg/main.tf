locals {
  tags = {
    Purpose     = "cx-nonprod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Low"
    ModifiedBy  = "OpenTofu"
  }
}

# Resource Group for CX Non-Production
module "cx_non_prod_rg" {
  source = "../../../../module/azure/resource-group"

  name     = "rg-cx-nprd"
  location = "UAE North"
  
  tags = local.tags
}