locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}


module "prod_rg" {
  source = "../../../../module/azure/resource-group"
  
  name     = "rg-prod"
  location = "UAE North"
  tags     = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
} 

