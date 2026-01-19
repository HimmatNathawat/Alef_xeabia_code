locals {
  tags = {
    Purpose     = "onlp-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "onlp"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

module "rg-qa" {
  source   = "../../../../module/azure/resource-group"
  name     = "rg-onlp"
  location = "UAE North"
  tags = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })

}
