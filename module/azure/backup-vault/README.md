# Azure Backup Vault Module

This Terraform module creates an Azure Backup Vault with VM backup policies and protected VM instances.

## Features

- **Long-term Retention**: Daily, weekly, monthly, and yearly backup retention policies
- **VM Protection**: Automatic protection of multiple VMs with configurable policies
- **Soft Delete**: Data protection with configurable soft delete settings
- **Cost-effective**: Standard tier for cost-effective backup solutions
- **Monitoring**: Optional diagnostic settings for backup monitoring
- **Flexible Scheduling**: Configurable backup times and timezone settings

## Usage

```hcl
module "backup_vault" {
  source = "../../module/azure/backup-vault"

  # Basic Configuration
  vault_name          = "bv-example"
  resource_group_name = "rg-example"
  location           = "East US"

  # Soft Delete Configuration
  soft_delete = "On"

  # Backup Policy Configuration
  create_vm_backup_policy = true
  vm_backup_policy_name   = "vm-backup-policy"
  time_zone              = "UTC"

  # Retention Settings
  daily_retention_days   = 7
  weekly_retention_days  = 4
  monthly_retention_days = 12
  yearly_retention_days  = 1

  # VM Backup Instances
  vm_backup_instances = {
    "vm1" = {
      virtual_machine_id = azurerm_virtual_machine.vm1.id
      policy_id         = null  # Will use the created policy
    }
    "vm2" = {
      virtual_machine_id = azurerm_virtual_machine.vm2.id
      policy_id         = null  # Will use the created policy
    }
  }

  # Monitoring
  enable_diagnostics = true
  log_analytics_workspace_id = "/subscriptions/.../workspaces/example"

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| vault_name | Name of the backup vault | string | yes |
| resource_group_name | Resource group name | string | yes |
| location | Azure region | string | yes |
| soft_delete | Enable soft delete (On/Off) | string | no |
| create_vm_backup_policy | Whether to create a backup policy | bool | no |
| vm_backup_policy_name | Name of the backup policy | string | no |
| time_zone | Timezone for backup schedules | string | no |
| daily_retention_days | Daily retention days | number | no |
| weekly_retention_days | Weekly retention weeks | number | no |
| monthly_retention_days | Monthly retention months | number | no |
| yearly_retention_days | Yearly retention years | number | no |
| vm_backup_instances | Map of VM backup configurations | map(object) | no |
| enable_diagnostics | Enable diagnostic settings | bool | no |
| log_analytics_workspace_id | Log Analytics workspace ID | string | no |
| tags | Tags to apply | map(string) | no |

## Outputs

| Name | Description |
|------|-------------|
| backup_vault_id | The ID of the backup vault |
| backup_vault_name | The name of the backup vault |
| vm_backup_policy_id | The backup policy ID |
| protected_vm_ids | IDs of protected VMs |

## Examples

### Basic Backup Vault

```hcl
module "basic_backup_vault" {
  source = "../../module/azure/backup-vault"

  vault_name          = "bv-basic"
  resource_group_name = "rg-example"
  location           = "East US"
  soft_delete        = "On"
}
```

### Backup Vault with Policy

```hcl
module "backup_vault_with_policy" {
  source = "../../module/azure/backup-vault"

  vault_name          = "bv-policy"
  resource_group_name = "rg-example"
  location           = "East US"
  soft_delete        = "On"

  create_vm_backup_policy = true
  vm_backup_policy_name   = "vm-backup-policy"
  time_zone              = "UTC"

  daily_retention_days   = 7
  weekly_retention_days  = 4
  monthly_retention_days = 12
  yearly_retention_days  = 1
}
```

### Backup Vault with VM Protection

```hcl
module "backup_vault_with_vms" {
  source = "../../module/azure/backup-vault"

  vault_name          = "bv-vms"
  resource_group_name = "rg-example"
  location           = "East US"
  soft_delete        = "On"

  create_vm_backup_policy = true
  vm_backup_policy_name   = "vm-backup-policy"

  vm_backup_instances = {
    "web-server" = {
      virtual_machine_id = azurerm_virtual_machine.web_server.id
      policy_id         = null
    }
    "db-server" = {
      virtual_machine_id = azurerm_virtual_machine.db_server.id
      policy_id         = null
    }
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- The module creates a Standard tier Recovery Services Vault for cost-effectiveness
- Soft delete provides additional data protection
- Multiple VMs can be protected using the same backup policy
- Retention policies support multiple tiers for comprehensive backup strategies
- Diagnostic settings enable monitoring and alerting for backup operations
