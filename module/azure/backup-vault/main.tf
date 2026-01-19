# Azure Backup Vault Module
# This module creates a comprehensive Azure Backup Vault with policies and VM backup support

# Data source for current client configuration
data "azurerm_client_config" "current" {}

# Common tags with Created timestamp (like resource-group module)
locals {
  common_tags = merge(var.tags, {
    Created = formatdate("YYYY-MM-DD", timestamp())
  })
}

# Backup Vault Resource
resource "azurerm_recovery_services_vault" "this" {
  name                = var.vault_name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Standard"
  soft_delete_enabled = var.soft_delete == "On" ? true : false

  tags = local.common_tags

  lifecycle {
    ignore_changes = [tags["Created"]]
  }
}

# Backup Policy for VMs
resource "azurerm_backup_policy_vm" "vm_policy" {
  count = var.create_vm_backup_policy ? 1 : 0

  name                = var.vm_backup_policy_name
  resource_group_name = var.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.this.name

  timezone = var.time_zone

  # Backup frequency and retention
  backup {
    frequency = "Daily"
    time      = "23:00"
  }

  retention_daily {
    count = var.daily_retention_days
  }

  retention_weekly {
    count    = var.weekly_retention_days
    weekdays = ["Sunday"]
  }

  retention_monthly {
    count    = var.monthly_retention_days
    weekdays = ["Sunday"]
    weeks    = ["First"]
  }

  retention_yearly {
    count    = var.yearly_retention_days
    weekdays = ["Sunday"]
    weeks    = ["First"]
    months   = ["January"]
  }
}

# Backup Instance for VMs
resource "azurerm_backup_protected_vm" "vm_backup" {
  for_each = var.vm_backup_instances

  resource_group_name = var.resource_group_name
  recovery_vault_name = azurerm_recovery_services_vault.this.name
  source_vm_id        = each.value.virtual_machine_id
  backup_policy_id    = var.create_vm_backup_policy ? azurerm_backup_policy_vm.vm_policy[0].id : each.value.policy_id

  depends_on = [azurerm_backup_policy_vm.vm_policy]
}

# Diagnostic Settings
resource "azurerm_monitor_diagnostic_setting" "backup_vault" {
  count = var.enable_diagnostics ? 1 : 0

  name                       = "backup-vault-diagnostics"
  target_resource_id         = azurerm_recovery_services_vault.this.id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  # Only enable supported categories for backup vaults
  enabled_metric {
    category = "AllMetrics"
  }
}
