# Update Managers Module

This Terraform module configures Azure Update Manager (formerly Azure Update Management) for virtual machines in a resource group. It creates maintenance configurations for monthly and weekly patching schedules, configures VM patch settings, and assigns VMs to maintenance windows.

## Features

- **Monthly Patching**: Configurable monthly maintenance window (default: 4th Sunday)
- **Weekly Patching**: Optional weekly patching schedule (default: Friday)
- **Multi-OS Support**: Supports both Windows and Linux VMs
- **Automatic VM Discovery**: Automatically discovers all VMs in the resource group
- **Patch Settings Configuration**: Configures VM patch settings for Update Manager compatibility
- **Flexible Scheduling**: Configurable time zones, durations, and start times
- **VM Exclusion**: Option to exclude specific VMs from patching
- **Classification Control**: Configurable update classifications for Windows and Linux

## Usage

```hcl
module "update_managers" {
  source = "../../module/azure/update_managers"

  resource_group_name           = "rg-vms"
  maintenance_configuration_name = "monthly-patching-prod"
  time_zone                     = "India Standard Time"
  monthly_start_date_time       = "2024-01-01 02:00"
  weekly_start_date_time        = "2024-01-05 01:00"
  window_duration               = "02:00"

  windows_classifications = ["Critical", "Security", "UpdateRollup"]
  linux_classifications   = ["Critical", "Security"]

  reboot_setting = "IfRequired"

  required_tags = {
    Purpose     = "Production"
    Owner       = "DevOps Team"
    Build       = "Terraform"
    Environment = "Prod"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    Created     = "2024-01-01"
  }

  costcentre_tag_value = "IT-001"

  excluded_vm_names = ["vm-excluded-1"]
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| resource_group_name | Resource group name containing VMs | string | yes | - |
| maintenance_configuration_name | Name for the Update Manager maintenance configuration | string | yes | - |
| time_zone | IANA/Windows time zone name used by the schedule | string | no | "India Standard Time" |
| monthly_start_date_time | Start date/time for monthly schedule (yyyy-MM-dd HH:mm) | string | yes | - |
| weekly_start_date_time | Start date/time for weekly schedule (yyyy-MM-dd HH:mm) | string | yes | - |
| window_duration | Maintenance window length (HH:mm, e.g., 02:00) | string | no | "02:00" |
| windows_classifications | Windows update classifications to include | list(string) | no | ["Critical", "Security"] |
| linux_classifications | Linux update classifications to include | list(string) | no | ["Critical", "Security"] |
| reboot_setting | Reboot behavior after patches: Always, IfRequired, Never | string | no | "IfRequired" |
| in_guest_user_patch_mode | In-guest patching mode (User, Auto) | string | no | "User" |
| required_tags | Required governance tags to apply on the maintenance configuration | map(string) | no | See below |
| costcentre_tag_value | Value for the mandatory 'costcentre' tag enforced by policy | string | no | "unset" |
| location | Azure region (e.g., centralindia) | string | no | "uaenorth" |
| excluded_vm_names | Optional list of VM names to exclude from patch settings and assignments | list(string) | no | [] |
| patch_settings_settle_seconds | Wait time after patch settings are applied before assigning maintenance configuration | number | no | 300 |

### Default Required Tags

```hcl
{
  Purpose     = "unset"
  Owner       = "unset"
  Build       = "unset"
  Environment = "unset"
  Data        = "unset"
  CrownJewel  = "unset"
  BIA         = "unset"
  Created     = "unset"
}
```

## Outputs

| Name | Description |
|------|-------------|
| maintenance_configuration_id | ID of the monthly maintenance configuration |
| vm_assignment_ids | Map of VM name to maintenance assignment resource IDs |
| target_virtual_machine_ids | List of VM resource IDs included in maintenance assignments |

## Examples

### Basic Monthly Patching

```hcl
module "update_managers" {
  source = "../../module/azure/update_managers"

  resource_group_name           = azurerm_resource_group.vms.name
  maintenance_configuration_name = "monthly-patching"
  monthly_start_date_time       = "2024-01-01 02:00"
  weekly_start_date_time        = "2024-01-05 01:00"

  required_tags = {
    Purpose     = "VM Patching"
    Owner       = "DevOps"
    Environment = "Production"
  }
  costcentre_tag_value = "IT-001"
}
```

### Windows-Only Patching

```hcl
module "update_managers" {
  source = "../../module/azure/update_managers"

  resource_group_name           = azurerm_resource_group.vms.name
  maintenance_configuration_name = "windows-patching"
  monthly_start_date_time       = "2024-01-01 02:00"
  weekly_start_date_time        = "2024-01-05 01:00"

  windows_classifications = ["Critical", "Security", "UpdateRollup", "FeaturePack"]
  linux_classifications   = []  # No Linux patches

  reboot_setting = "IfRequired"
}
```

### Aggressive Patching Schedule

```hcl
module "update_managers" {
  source = "../../module/azure/update_managers"

  resource_group_name           = azurerm_resource_group.vms.name
  maintenance_configuration_name = "aggressive-patching"
  monthly_start_date_time       = "2024-01-01 01:00"
  weekly_start_date_time        = "2024-01-05 00:00"
  window_duration               = "04:00"  # 4-hour window

  windows_classifications = ["Critical", "Security", "UpdateRollup", "FeaturePack", "Definition"]
  linux_classifications   = ["Critical", "Security", "Other"]

  reboot_setting = "Always"
  in_guest_user_patch_mode = "Auto"
}
```

### With VM Exclusions

```hcl
module "update_managers" {
  source = "../../module/azure/update_managers"

  resource_group_name           = azurerm_resource_group.vms.name
  maintenance_configuration_name = "selective-patching"
  monthly_start_date_time       = "2024-01-01 02:00"
  weekly_start_date_time        = "2024-01-05 01:00"

  excluded_vm_names = [
    "vm-unsupported-image",
    "vm-custom-config",
    "vm-test"
  ]

  required_tags = {
    Purpose     = "Selective Patching"
    Owner       = "DevOps"
    Environment = "Production"
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |
| azapi | >= 1.13.0 |
| time | >= 0.9.1 |

## Notes

- The module automatically discovers all VMs in the specified resource group
- VMs are filtered by OS type (Windows/Linux) for appropriate patch settings
- Monthly schedule defaults to "Month Fourth Sunday" (configurable via recur_every)
- Weekly schedule defaults to "Week Friday" (configurable via recur_every)
- Patch settings are applied to VMs before maintenance assignments
- A delay (default 300 seconds) is included to allow Azure to register patch settings
- Windows VMs require:
  - `provisionVMAgent = true`
  - `enableAutomaticUpdates = true`
  - `patchMode = "AutomaticByPlatform"`
  - `bypassPlatformChecksOnUserSchedule = true`
- Linux VMs require:
  - `patchMode = "AutomaticByPlatform"`
  - `bypassPlatformChecksOnUserSchedule = true`
- Excluded VMs are not modified and not assigned to maintenance configurations
- The module creates both monthly and weekly maintenance configurations
- All VMs are assigned to both monthly and weekly configurations
- Time zone should match your operational time zone (e.g., "India Standard Time", "UTC")
- Window duration format: "HH:mm" (e.g., "02:00" for 2 hours)
- Start date/time format: "yyyy-MM-dd HH:mm" (e.g., "2024-01-01 02:00")
