locals {
  tags = {
    Purpose     = "monitoring-rg"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "monitoring-rg"
    Data        = "PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    ModifiedBy  = "OpenTofu"
  }
}
module "monitoring_rg" {
  source = "../../../../module/azure/resource-group"
  
  name     = "rg-monitoring"
  location = "UAE North"
  tags     = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
} 