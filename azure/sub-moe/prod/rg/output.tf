# ------------------------------------------------------------
# Resource Group Outputs for MOE Infrastructure
# ------------------------------------------------------------

output "rg_moe" {
  description = "Resource group details for MOE infrastructure"
  value = {
    name     = "rg-moe"
    location = "UAE North"
    tags     = local.tags
  }
}
