terraform {
  required_providers {
    azapi = {
      source  = "azure/azapi"
      version = ">= 1.13.0"
    }
    time = {
      source  = "hashicorp/time"
      version = ">= 0.9.1"
    }
  }
}

data "azurerm_resource_group" "rg" {
  name = var.resource_group_name
}

data "azurerm_resources" "rg_vms" {
  # Fetch all ARM VMs in the specified resource group so we can
  # create individual maintenance assignments per VM.
  resource_group_name = data.azurerm_resource_group.rg.name
  type                = "Microsoft.Compute/virtualMachines"
}

data "azapi_resource" "vm" {
  for_each = local.vm_ids

  type        = "Microsoft.Compute/virtualMachines@2023-09-01"
  resource_id = each.value

  response_export_values = [
    "properties.storageProfile.osDisk.osType"
  ]
}

locals {
  vm_ids = {
    for r in data.azurerm_resources.rg_vms.resources : r.name => r.id
    if !contains(var.excluded_vm_names, r.name)
  }

  vm_details = {
    # azapi_resource returns an object; no jsondecode needed.
    for name, res in data.azapi_resource.vm : name => res.output
  }

  windows_vm_ids = {
    for name, id in local.vm_ids : name => id
    # Some VMs may not expose osDisk/osType; guard with try to avoid errors.
    if try(lower(local.vm_details[name].properties.storageProfile.osDisk.osType), "") == "windows"
  }

  linux_vm_ids = {
    for name, id in local.vm_ids : name => id
    if try(lower(local.vm_details[name].properties.storageProfile.osDisk.osType), "") == "linux"
  }
}

resource "azurerm_maintenance_configuration" "monthly_patching" {
  name                     = var.maintenance_configuration_name
  location                 = data.azurerm_resource_group.rg.location
  resource_group_name      = data.azurerm_resource_group.rg.name
  scope                    = "InGuestPatch"
  visibility               = "Custom"
  in_guest_user_patch_mode = var.in_guest_user_patch_mode
  tags = merge(
    var.required_tags,
    {
      costcentre = var.costcentre_tag_value
    }
  )

  install_patches {
    windows {
      classifications_to_include = var.windows_classifications
    }
    linux {
      classifications_to_include = var.linux_classifications
    }
    reboot = var.reboot_setting
  }

  window {
    start_date_time = var.monthly_start_date_time
    duration        = var.window_duration
    time_zone       = var.time_zone
    recur_every     = "Month Fourth Sunday" # monthly schedule
  }
  lifecycle {
    ignore_changes = [
      tags
    ]
  }
}

# -------------------------------
# WEEKLY – EVERY FRIDAY
# -------------------------------
resource "azurerm_maintenance_configuration" "weekly_patching" {
  name                     = "${var.maintenance_configuration_name}-weekly-friday"
  location                 = data.azurerm_resource_group.rg.location
  resource_group_name      = data.azurerm_resource_group.rg.name
  scope                    = "InGuestPatch"
  visibility               = "Custom"
  in_guest_user_patch_mode = "User"

  tags = merge(
    var.required_tags,
    { costcentre = var.costcentre_tag_value }
  )

  install_patches {
    windows {
      classifications_to_include = var.windows_classifications
    }
    linux {
      classifications_to_include = var.linux_classifications
    }
    reboot = "Never"
  }

  lifecycle {
  ignore_changes = [
    tags,
    install_patches[0].reboot
  ]
}

  window {
    start_date_time = var.weekly_start_date_time
    duration        = var.window_duration
    time_zone       = var.time_zone
    recur_every     = "Week Friday"
  }
}
 
 # -------------------------------
# VM ASSIGNMENTS – WEEKLY
# -------------------------------
resource "azurerm_maintenance_assignment_virtual_machine" "weekly_vm" {
  for_each = local.vm_ids

  location                     = data.azurerm_resource_group.rg.location
  maintenance_configuration_id = azurerm_maintenance_configuration.weekly_patching.id
  virtual_machine_id           = each.value

  depends_on = [
    azapi_update_resource.windows_patch_settings,
    azapi_update_resource.linux_patch_settings,
    time_sleep.after_patch_settings
  ]
}

resource "azurerm_maintenance_assignment_virtual_machine" "vm" {
  for_each = local.vm_ids

  location                     = data.azurerm_resource_group.rg.location
  maintenance_configuration_id = azurerm_maintenance_configuration.monthly_patching.id
  virtual_machine_id           = each.value

  # Ensure Windows VM patch settings are applied (and settled) before assignments.
  depends_on = [
    azapi_update_resource.windows_patch_settings,
    azapi_update_resource.linux_patch_settings,
    time_sleep.after_patch_settings
  ]
}

# Ensure Windows VMs meet Update Manager prerequisites.
resource "azapi_update_resource" "windows_patch_settings" {
  for_each = local.windows_vm_ids

  type        = "Microsoft.Compute/virtualMachines@2023-09-01"
  resource_id = each.value

  # Body must be an HCL object (not jsonencode) with azapi 2.x+
  body = {
    properties = {
      additionalCapabilities = {
        bypassPlatformChecksOnUserSchedule = true
      }

      osProfile = {
        windowsConfiguration = {
          provisionVMAgent       = true
          enableAutomaticUpdates = true

          patchSettings = {
            patchMode = "AutomaticByPlatform"
            # Azure Update Manager requires this flag to allow user-scheduled patch windows.
            bypassPlatformChecksOnUserSchedule       = true
            bypassPlatformSafetyChecksOnUserSchedule = true
          }
        }
      }
    }
  }
}

# Ensure Linux VMs meet Update Manager prerequisites.
resource "azapi_update_resource" "linux_patch_settings" {
  for_each = local.linux_vm_ids

  type        = "Microsoft.Compute/virtualMachines@2023-09-01"
  resource_id = each.value

  body = {
    properties = {
      additionalCapabilities = {
        bypassPlatformChecksOnUserSchedule = true
      }

      osProfile = {
        linuxConfiguration = {
          patchSettings = {
            patchMode                                = "AutomaticByPlatform"
            bypassPlatformChecksOnUserSchedule       = true
            bypassPlatformSafetyChecksOnUserSchedule = true
          }
        }
      }
    }
  }
}

resource "time_sleep" "after_patch_settings" {
  depends_on = [
    azapi_update_resource.windows_patch_settings,
    azapi_update_resource.linux_patch_settings
  ]
  # Allow more time for patch mode changes to take effect before assignments.
  # Some VMs take longer to honor patchMode/bypass settings; make this configurable per env.
  create_duration = format("%ss", var.patch_settings_settle_seconds)
}


