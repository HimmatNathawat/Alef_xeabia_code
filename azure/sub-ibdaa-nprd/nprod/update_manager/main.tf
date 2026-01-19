module "update_manager" {
  source = "../../../../module/azure/update_managers"

  # Root-defined values; variables.tf not required
  resource_group_name            = "rg-ibdaa-nprod"
  maintenance_configuration_name = "monthly-patch-mconf-ibdaa-nprod"
  location                       = "uaenorth"
  time_zone                      = "Arabian Standard Time"
  monthly_start_date_time = "2025-10-26 01:00" # FOURTH SUNDAY
  weekly_start_date_time  = "2025-10-03 01:00" # FRIDAY
  window_duration                = "02:00"            # HH:mm as required by API
  windows_classifications        = ["Critical", "Security"]
  linux_classifications          = ["Critical", "Security"]
  reboot_setting                 = "IfRequired"
  scope_locations                = []
  scope_resource_groups          = []
  costcentre_tag_value           = "default-costcentre" # update to your required tag value
  required_tags = {
    Purpose     = "ibdaa-nprd-update-management"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Medium"
    Created     = formatdate("YYYY-MM-DD", timestamp())
  }
  excluded_vm_names              = ["win-vm-ibdaa-nprod"]

   depends_on = [
    azapi_resource.update_manager_weekly_exemption
  ]
}

data "azurerm_resource_group" "rg_ibdaa" {
  name = "rg-ibdaa-nprod"
}

resource "azapi_resource" "update_manager_weekly_exemption" {
  type      = "Microsoft.Authorization/policyExemptions@2024-12-01-preview"
  name      = "exempt-update-manager-weekly"
  parent_id = data.azurerm_resource_group.rg_ibdaa.id

  body = {
    properties = {
      policyAssignmentId = "/providers/Microsoft.Management/managementGroups/rgms_alefeducation/providers/Microsoft.Authorization/policyAssignments/Require-Multiple-Tags"
      exemptionCategory  = "Waiver"
      description        = "Exemption for Azure Update Manager weekly maintenance assignment which does not support tags"
      displayName        = "Update Manager Weekly Patch Exemption"
    }
  }

  # Optional: skip schema validation if still needed
  schema_validation_enabled = true
}


