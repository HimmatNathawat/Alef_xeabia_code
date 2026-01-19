locals {
  tags = {
    Purpose     = "INA-fw-rg"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production-INA"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}
module "ina_fw_rg" {
  source = "../../../../module/azure/resource-group"
  
  name     = "rg-ina"
  location = "indonesiacentral"
  tags     = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
} 