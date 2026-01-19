module "update_manager" {
  source = "../../../../module/azure/update_managers"

  # Root-defined values; variables.tf not required
  resource_group_name            = "rg-nprd"
  maintenance_configuration_name = "monthly-patch-mconf-nprd"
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
  excluded_vm_names              = ["Pentest-infosec", "windows-test-vm", "window-database-migration"]

   required_tags = {
    Purpose     = "gcc-update-management"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Medium"
    Created     = formatdate("YYYY-MM-DD", timestamp())
  }
}