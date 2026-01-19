locals {
  tags = {
    Purpose     = "security-rg"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production-Security"
    Data        = "PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}
module "security_rg" {
  source = "../../../../module/azure/resource-group"
  
  name     = "rg-security"
  location = "UAE North"
  tags     = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
} 