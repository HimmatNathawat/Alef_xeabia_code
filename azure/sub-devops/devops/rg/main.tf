locals {
  tags = {
    Purpose     = "devops"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Low"
    ModifiedBy  = "OpenTofu"
  }
}


module "devops_rg" {
  source = "../../../../module/azure/resource-group"
  
  name     = "rg-devops"
  location = "UAE North"
  tags     = local.tags
} 


