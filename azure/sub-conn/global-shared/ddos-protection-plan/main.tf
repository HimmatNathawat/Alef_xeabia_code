locals {
  tags = {
    Purpose     = "connectivity-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }
}
# Global DDoS Protection Plan
# This plan will be shared across all VNets in the organization

module "ddos_protection_plan" {
  source = "../../../../module/azure/ddos-protection-plan"
  
  name                = "global-ddos-protection-plan"
  location            = "UAE North"
  resource_group_name = "global-shared"
  tags = merge(local.tags, {
    Purpose     = "ddos-protection"
    Environment = "global"
    Created     = formatdate("YYYY-MM-DD", timestamp())
  })
}
