locals {
  tags = {
    Purpose     = "cx-prod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

# Resource Group for CX Production
module "cx_prd_rg" {
  source = "../../../../module/azure/resource-group"

  name     = "rg-cx-prd"
  location = "UAE North"
  
  tags = local.tags
}