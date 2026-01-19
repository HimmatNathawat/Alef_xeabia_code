locals {
  tags = {
    Purpose     = "connectivity-infrastructure-itops"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

module "itops_non_prod_rg" {
  source = "../../../../module/azure/resource-group"
  
  name     = "rg-conn-itops-nprod"
  location = "UAE North"
  tags     = local.tags
}
