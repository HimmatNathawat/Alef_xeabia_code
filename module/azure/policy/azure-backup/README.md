## Audit: Azure Backup enabled for VMs

Assigns the built‑in Azure Policy to audit whether Azure Backup is enabled on virtual machines in a Management Group. Uses AuditIfNotExists effect and a system-assigned identity.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| policy_assignment_name | Name of the policy assignment | string | no |
| policy_definition_id | ID of the policy definition | string | no |
| management_group_id | Display name of the management group where the policy will be assigned | string | yes |
| display_name | Display name for the policy assignment | string | no |
| description | Description for the policy assignment | string | no |
| enforce | Whether to enforce the policy or just audit | bool | no |

### Outputs

- `policy_assignment_id` – ID of the created policy assignment
- `policy_assignment_name` – Name of the created policy assignment
- `policy_assignment_display_name` – Display name of the created policy assignment


