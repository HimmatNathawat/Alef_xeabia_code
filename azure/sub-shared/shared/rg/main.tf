locals {
  tags = {
    Purpose     = "Shared"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"  
    BIA         = "High"
  }
}

module "rg-shared" {
  source   = "../../../../module/azure/resource-group"
  name     = "rg-shared"
  location = "UAE North"
  tags = local.tags
}
