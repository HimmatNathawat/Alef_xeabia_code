locals {
  tags = {
    Purpose     = "itops-prod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}

# Resource Group for ITOps Production
module "itops_prod_rg" {
  source = "../../../../module/azure/resource-group"

  name     = "rg-itops-prod"
  location = "UAE North"
  
  tags = local.tags
}