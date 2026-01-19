locals {
  tags = {
    Purpose     = "IDN-rg"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production-IDN"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}
module "idn_rg" {
  source = "../../../../module/azure/resource-group"
  
  name     = "rg-idn"
  location = "indonesiacentral"
  tags = local.tags
} 
