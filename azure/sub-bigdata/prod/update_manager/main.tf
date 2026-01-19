module "update_manager" {
  source = "../../../../module/azure/update_managers"

  # Root-defined values; variables.tf not required
  resource_group_name            = "rg-bg-prod"
  maintenance_configuration_name = "monthly-patch-mconf-bg-prod"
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
  excluded_vm_names = [
    "bi-gateway-prod",
    "tableau-bridge-prod"
  ]
}
