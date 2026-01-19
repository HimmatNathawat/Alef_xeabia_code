module "update_manager" {
  source = "../../../../module/azure/update_managers"

  # Root-defined values; variables.tf not required
  resource_group_name            = "rg-bg-nprod"
  maintenance_configuration_name = "monthly-patch-mconf-bg-nprod"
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
  patch_settings_settle_seconds  = 600
  required_tags = {
    Purpose     = "bigdata-nprod-update-management"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "No"
    BIA         = "Medium"
    Created     = formatdate("YYYY-MM-DD", timestamp())
  }
  # Exclude only the Splunk VM which uses an image unsupported by Update Manager.
  # Exclude VMs whose current images are not compatible with Update Manager.
  excluded_vm_names = [
    "splunk-server-bg-nprod",   # Unsupported image for guest patching
    "kafka-testing-vm",         # Fails prerequisite check
    "tableau-bridge-nprd",      # Fails prerequisite check
    "bi-gateway-nprd"           # Fails prerequisite check
  ]
}