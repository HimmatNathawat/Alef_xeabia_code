locals {
  tags = {
    Purpose     = "connectivity-infrastructure-itops"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}

module "itops_conn_prod_rg" {
  source = "../../../../module/azure/resource-group"
  
  name     = "rg-conn-itops-prod"
  location = "UAE North"
  tags     = merge(local.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}
