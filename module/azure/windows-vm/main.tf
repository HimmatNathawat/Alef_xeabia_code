# ------------------------------------------------------------
# Windows Virtual Machine Module
# ------------------------------------------------------------

locals {
  vm_names = keys(var.vms)

  # Determine admin password source
  admin_password = var.use_key_vault_credentials ? data.azurerm_key_vault_secret.admin_password[0].value : var.admin_pass

  # Common tags with Created timestamp
  common_tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}

# ------------------------------------------------------------
# Data source for Key Vault secret (only if using Key Vault)
# ------------------------------------------------------------
data "azurerm_key_vault_secret" "admin_password" {
  count        = var.use_key_vault_credentials ? 1 : 0
  name         = var.admin_password_secret_name
  key_vault_id = var.key_vault_id
}

# ------------------------------------------------------------
# Data source for current client configuration
# ------------------------------------------------------------
data "azurerm_client_config" "current" {}

# ------------------------------------------------------------
# NSG per VM (if enabled)
# ------------------------------------------------------------
resource "azurerm_network_security_group" "nsg" {
  for_each = var.enable_nsg ? var.vms : {}

  name                = "nsg-${each.key}"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = local.common_tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# ------------------------------------------------------------
# NSG Rules
# ------------------------------------------------------------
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

  name                         = each.value.rule.name
  priority                     = each.value.rule.priority
  direction                    = each.value.rule.direction
  access                       = each.value.rule.access
  protocol                     = each.value.rule.protocol
  source_port_range            = each.value.rule.source_port_range
  destination_port_range       = each.value.rule.destination_port_range
  source_address_prefixes      = each.value.rule.source_address_prefixes
  destination_address_prefixes = each.value.rule.destination_address_prefixes
  resource_group_name          = var.resource_group_name
  network_security_group_name  = azurerm_network_security_group.nsg[each.value.vm_key].name

  depends_on = [azurerm_network_security_group.nsg]
}

# ------------------------------------------------------------
# Public IP (if enabled)
# ------------------------------------------------------------
resource "azurerm_public_ip" "pip" {
  for_each = { for k, v in var.vms : k => v if v.enable_public_ip }

  name                = "${each.key}-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = var.pip_allocation_method
  sku                 = var.pip_sku
  tags                = local.common_tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# ------------------------------------------------------------
# Network Interface
# ------------------------------------------------------------
resource "azurerm_network_interface" "nic" {
  for_each = var.vms

  name                = "${each.key}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = var.private_ip_address_allocation
    public_ip_address_id          = each.value.enable_public_ip ? azurerm_public_ip.pip[each.key].id : null
  }

  tags = local.common_tags

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }
}

# ------------------------------------------------------------
# NSG Association
# ------------------------------------------------------------
resource "azurerm_network_interface_security_group_association" "nsg_association" {
  for_each = var.enable_nsg ? var.vms : {}

  network_interface_id      = azurerm_network_interface.nic[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id

  depends_on = [azurerm_network_security_group.nsg, azurerm_network_interface.nic]
}

# ------------------------------------------------------------
# Windows Virtual Machines
# ------------------------------------------------------------
resource "azurerm_windows_virtual_machine" "vm" {
  for_each = var.vms
  name     = each.key
  # Ensure valid Windows computer name (<=15 chars, no trailing dash)
  # Ensure valid computer name: trim to 15 chars, remove trailing dash if any
  computer_name       = trimsuffix(substr(lookup(each.value, "computer_name", each.key), 0, 15), "-")
  resource_group_name = var.resource_group_name
  location            = var.location
  size                = each.value.size
  admin_username      = var.admin_user
  admin_password      = local.admin_password

  network_interface_ids = [azurerm_network_interface.nic[each.key].id]

  os_disk {
    caching              = each.value.os_disk_caching
    storage_account_type = each.value.os_disk_type
    disk_size_gb         = each.value.disk_size
  }

  source_image_reference {
    publisher = each.value.os_image.publisher
    offer     = each.value.os_image.offer
    sku       = each.value.os_image.sku
    version   = each.value.os_image.version
  }

  provision_vm_agent = true

  patch_mode            = "AutomaticByOS"
  patch_assessment_mode = "AutomaticByPlatform"

  tags = merge(local.common_tags, each.value.tags)

  lifecycle {
    prevent_destroy = true
    ignore_changes  = [tags["Created"]]
  }

  dynamic "boot_diagnostics" {
    for_each = var.enable_boot_diagnostics ? [1] : []
    content {
      storage_account_uri = var.boot_diagnostics_storage_account != null ? var.boot_diagnostics_storage_account : null
    }
  }
}

# ------------------------------------------------------------
# Backup
# ------------------------------------------------------------
resource "azurerm_backup_protected_vm" "vm_backup" {
  for_each = var.enable_backup ? var.vms : {}

  resource_group_name = var.resource_group_name
  recovery_vault_name = var.backup_vault_name
  source_vm_id        = azurerm_windows_virtual_machine.vm[each.key].id
  backup_policy_id    = var.backup_policy_id

  depends_on = [azurerm_windows_virtual_machine.vm]
}

# ------------------------------------------------------------
# Diagnostics
# ------------------------------------------------------------
resource "azurerm_monitor_diagnostic_setting" "vm_diagnostics" {
  for_each = var.enable_diagnostics && var.log_analytics_workspace_id != null ? azurerm_windows_virtual_machine.vm : {}

  name                       = "diag-${each.key}"
  target_resource_id         = each.value.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_metric {
    category = "AllMetrics"
  }
}

# ------------------------------------------------------------
# SentinelOne Extension for Windows VMs
# ------------------------------------------------------------
resource "azurerm_virtual_machine_extension" "sentinelone" {
  for_each = var.enable_sentinelone ? {
    for k, v in azurerm_windows_virtual_machine.vm : k => v
    if var.vms[k].enable_sentinelone
  } : {}

  name                       = var.sentinelone_extension_name
  virtual_machine_id         = each.value.id
  publisher                  = var.sentinelone_publisher
  type                       = var.sentinelone_type
  type_handler_version       = var.sentinelone_type_handler_version
  auto_upgrade_minor_version = var.sentinelone_auto_upgrade_minor_version

  timeouts {
    create = var.sentinelone_timeout_create
    delete = var.sentinelone_timeout_delete
  }

  provisioner "local-exec" {
    command    = var.sentinelone_provision_command
    on_failure = continue
    when       = create
  }

  settings = <<SETTINGS
    {
      "SiteToken": "${var.sentinelone_site_token}",
      "WindowsAgentVersion": "${var.sentinelone_agent_version}"
    }
SETTINGS

  protected_settings = <<PROTECTED_SETTINGS
    {
      "SentinelOneConsoleAPIKey": "${var.sentinelone_console_api_token}"
    }
PROTECTED_SETTINGS

  tags = local.common_tags

  lifecycle {
    ignore_changes = [tags["Created"]]
  }

  depends_on = [azurerm_windows_virtual_machine.vm]
}

# -------------------------------------------------------------
# - VM Extension to set up Azure Disk Encryption (Data at Rest)
# -------------------------------------------------------------
resource "azurerm_virtual_machine_extension" "ade" {
  for_each                   = azurerm_windows_virtual_machine.vm  # Iterate over the VMs
  name                        = "AzureDiskEncryption"
  virtual_machine_id          = each.value.id  # Access each VM's ID
  publisher                   = "Microsoft.Azure.Security"
  type                        = "AzureDiskEncryption"
  type_handler_version        = "2.2"
  auto_upgrade_minor_version  = var.auto_upgrade_minor_version

  settings = <<SETTINGS
  {
    "EncryptionOperation"         : "EnableEncryption",
    "KeyVaultURL"                 : "${var.key_vault_uri}",
    "KeyVaultResourceId"          : "${var.key_vault_id}",
    "KekVaultResourceId"          : "${var.key_vault_id}",
    "KeyEncryptionAlgorithm"      : "${var.key_encryption_algorithm}",
    "VolumeType"                  : "${var.volume_type}"
  }
  SETTINGS

  tags = local.common_tags

  lifecycle {
    ignore_changes = [tags["Created"]]
  }

  depends_on = [azurerm_windows_virtual_machine.vm]  # Ensure VM creation happens before applying the extension
}