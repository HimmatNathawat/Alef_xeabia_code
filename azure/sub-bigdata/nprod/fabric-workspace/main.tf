module "fabric_workspace_bg_nprod" {
  source                = "../../../../module/azure/fabric-workspace"
  workspace_name        = "fabric-bg-nprod-workspace"
  capacity_display_name = "fabricbgnprod"
  description           = "Workspace for non-prod environment"
}