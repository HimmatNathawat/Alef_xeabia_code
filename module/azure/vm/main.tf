locals {
  vm_names = keys(var.vms)

  # Determine admin password source
  admin_password = var.use_key_vault_credentials ? data.azurerm_key_vault_secret.admin_password[0].value : var.admin_pass

  # Common tags with Created timestamp (like resource-group module)
  common_tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}

# Data source for Key Vault secret (only if using Key Vault)
data "azurerm_key_vault_secret" "admin_password" {
  count        = var.use_key_vault_credentials ? 1 : 0
  name         = var.admin_password_secret_name
  key_vault_id = var.key_vault_id
}

# Data source for current client configuration
data "azurerm_client_config" "current" {}

# Network Security Groups for each VM
resource "azurerm_network_security_group" "nsg" {
  for_each = var.enable_nsg ? var.vms : {}

  name                = "nsg-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name

  tags = local.common_tags

  lifecycle {
    ignore_changes = [tags["Created"]]
  }
}

# NSG Security Rules for each VM
resource "azurerm_network_security_rule" "nsg_rules" {
  for_each = var.enable_nsg ? {
    for combo in flatten([
      for vm_key, vm in var.vms : [
        for rule in var.nsg_rules : {
          key    = "${vm_key}-${rule.name}"
          vm_key = vm_key
          rule   = rule
        }
      ]
    ]) : combo.key => combo
  } : {}

  name                        = each.value.rule.name
  priority                    = each.value.rule.priority
  direction                   = each.value.rule.direction
  access                      = each.value.rule.access
  protocol                    = try(var.nsg_rule_overrides[each.value.vm_key][each.value.rule.name].protocol, each.value.rule.protocol)
  source_port_range           = each.value.rule.source_port_range
  destination_port_range      = each.value.rule.destination_port_range
  source_address_prefix       = try(var.nsg_rule_overrides[each.value.vm_key][each.value.rule.name].source_address_prefix, each.value.rule.source_address_prefix)
  source_address_prefixes     = try(var.nsg_rule_overrides[each.value.vm_key][each.value.rule.name].source_address_prefixes, each.value.rule.source_address_prefixes)
  destination_address_prefix  = each.value.rule.destination_address_prefix
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.nsg[each.value.vm_key].name

  depends_on = [azurerm_network_security_group.nsg]
}

# Public IP for VMs that need it
resource "azurerm_public_ip" "pip" {
  for_each = { for k, v in var.vms : k => v if v.enable_public_ip }

  name                = coalesce(each.value.public_ip_name, "${each.key}-pip")
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = local.common_tags

  lifecycle {
    ignore_changes = [
      tags["Created"], # avoid drift on system-managed Created tag
    ]
  }
}

# NIC for each VM
resource "azurerm_network_interface" "nic" {
  for_each = var.vms

  name                = "${each.key}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = each.value.enable_public_ip ? azurerm_public_ip.pip[each.key].id : null
  }

  tags = local.common_tags

  lifecycle {
    ignore_changes = [
      tags["Created"], ip_configuration[0].public_ip_address_id
    ]
  }
}

# Associate NSG with NICs
resource "azurerm_network_interface_security_group_association" "nsg_association" {
  for_each = var.enable_nsg ? var.vms : {}

  network_interface_id      = azurerm_network_interface.nic[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id

  depends_on = [azurerm_network_security_group.nsg, azurerm_network_interface.nic]
}

# Linux VM
resource "azurerm_linux_virtual_machine" "vm" {
  for_each                        = var.vms
  name                            = each.key
  resource_group_name             = var.resource_group_name
  location                        = var.location
  size                            = each.value.size
  admin_username                  = var.admin_user
  admin_password                  = local.admin_password
  disable_password_authentication = false
  custom_data                     = each.value.custom_data
  encryption_at_host_enabled      = var.encryption_at_host_enabled
  patch_mode                      = each.value.patch_mode

  bypass_platform_safety_checks_on_user_schedule_enabled = each.value.bypass_platform_safety_checks_on_user_schedule_enabled

  network_interface_ids = [
    azurerm_network_interface.nic[each.key].id
  ]

  os_disk {
    caching              = each.value.os_disk_caching
    storage_account_type = each.value.os_disk_type
    disk_size_gb         = each.value.disk_size
  }

  # Priority:
  # If cross-subscription image ID is provided → use it
  # Else if compute_gallery_image block exists → build same-subscription SIG path
  # Else → use custom image ID (if any)
  source_image_id = (
    contains(keys(var.cross_subscription_image_ids), each.key)
    ? var.cross_subscription_image_ids[each.key]
    : (
      each.value.compute_gallery_image != null
      ? "/subscriptions/${data.azurerm_client_config.current.subscription_id}/resourceGroups/${var.compute_gallery_resource_group_name}/providers/Microsoft.Compute/galleries/${each.value.compute_gallery_image.gallery_name}/images/${each.value.compute_gallery_image.image_name}/versions/${each.value.compute_gallery_image.version}"
      : each.value.custom_image_id
    )
  )

  dynamic "source_image_reference" {
    for_each = (
      each.value.custom_image_id == null &&
      each.value.compute_gallery_image == null &&
      !contains(keys(var.cross_subscription_image_ids), each.key)
    ) ? [1] : []
    content {
      publisher = each.value.source_image_reference.publisher
      offer     = each.value.source_image_reference.offer
      sku       = each.value.source_image_reference.sku
      version   = each.value.source_image_reference.version
    }
  }

  dynamic "plan" {
    for_each = each.value.image_plan != null ? [1] : []
    content {
      name      = each.value.image_plan.name
      product   = each.value.image_plan.product
      publisher = each.value.image_plan.publisher
    }
  }

  tags = local.common_tags

  # Platform safety checks on user-scheduled maintenance (configurable via variable)
  # bypass_platform_safety_checks_on_user_schedule_enabled = var.bypass_platform_safety_checks_on_user_schedule_enabled

  # Secure boot and vTPM settings
  secure_boot_enabled = each.value.secure_boot_enabled
  vtpm_enabled        = each.value.vtpm_enabled

  # VM agent platform updates
  #vm_agent_platform_updates_enabled = each.value.vm_agent_platform_updates_enabled

  # System assigned identity
  dynamic "identity" {
    for_each = (
      each.value.enable_system_assigned_identity || try(length(each.value.user_assigned_identity_ids) > 0, false)
    ) ? [1] : []
    content {
      type = (
        each.value.enable_system_assigned_identity && try(length(each.value.user_assigned_identity_ids) > 0, false)
        ) ? "SystemAssigned, UserAssigned" : (
        each.value.enable_system_assigned_identity ? "SystemAssigned" : "UserAssigned"
      )
      identity_ids = try(each.value.user_assigned_identity_ids, null)
    }
  }

  lifecycle {
    ignore_changes = [
      tags["Created"]
    ]
  }

  # Boot diagnostics
  dynamic "boot_diagnostics" {
    for_each = var.enable_boot_diagnostics ? [1] : []
    content {
      storage_account_uri = var.boot_diagnostics_storage_account != null ? var.boot_diagnostics_storage_account : null
    }
  }
}


# Backup Instance for VMs
resource "azurerm_backup_protected_vm" "vm_backup" {
  for_each = var.enable_backup ? var.vms : {}

  resource_group_name = var.resource_group_name
  recovery_vault_name = var.backup_vault_name
  source_vm_id        = azurerm_linux_virtual_machine.vm[each.key].id
  backup_policy_id    = var.backup_policy_id

  depends_on = [azurerm_linux_virtual_machine.vm]
}

# Diagnostic Settings for VMs
resource "azurerm_monitor_diagnostic_setting" "vm_diagnostics" {
  for_each = var.enable_diagnostics && (var.log_analytics_workspace_id != null || var.storage_account_id != null) ? azurerm_linux_virtual_machine.vm : {}

  name                       = "diag-${each.key}"
  target_resource_id         = each.value.id
  log_analytics_workspace_id = var.log_analytics_workspace_id
  storage_account_id         = var.storage_account_id

  enabled_metric {
    category = "AllMetrics"
  }
}

# Diagnostic Settings for individual VM NSGs
resource "azurerm_monitor_diagnostic_setting" "nsg_diagnostics" {
  for_each = var.enable_nsg && var.enable_diagnostics && (var.log_analytics_workspace_id != null || var.storage_account_id != null) ? var.vms : {}

  name                       = "nsg-diag-${each.key}"
  target_resource_id         = azurerm_network_security_group.nsg[each.key].id
  log_analytics_workspace_id = var.log_analytics_workspace_id
  storage_account_id         = var.storage_account_id

  enabled_log {
    category = "NetworkSecurityGroupEvent"
  }

  enabled_log {
    category = "NetworkSecurityGroupRuleCounter"
  }
}

# SentinelOne Extension for VMs
resource "azurerm_virtual_machine_extension" "sentinelone" {
  for_each = var.enable_sentinelone ? {
    for k, v in azurerm_linux_virtual_machine.vm : k => v
    if var.vms[k].enable_sentinelone
  } : {}

  name                       = "SentinelOneLinuxExtension"
  virtual_machine_id         = each.value.id
  publisher                  = "SentinelOne.LinuxExtension"
  type                       = "LinuxExtension"
  type_handler_version       = var.sentinelone_type_handler_version
  auto_upgrade_minor_version = true

  settings = jsonencode({
    LinuxAgentVersion = var.sentinelone_agent_version
    SiteToken         = var.sentinelone_site_token
  })

  protected_settings = jsonencode({
    SentinelOneConsoleAPIKey = var.sentinelone_console_api_token
  })

  tags = local.common_tags

  lifecycle {
    ignore_changes = [tags["Created"]]
  }
}
