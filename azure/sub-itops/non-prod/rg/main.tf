locals {
  tags = {
    Purpose     = "itops-nonprod"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Low"
    ModifiedBy  = "OpenTofu"
  }
}

# Resource Group for ITOps Non-Production
module "itops_nprod_rg" {
  source = "../../../../module/azure/resource-group"

  name     = "rg-itops-nprod"
  location = "UAE North"
  
  tags = local.tags
}