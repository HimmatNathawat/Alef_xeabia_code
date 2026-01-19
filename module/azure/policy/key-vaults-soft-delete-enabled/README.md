## Key vaults should have soft delete enabled

Assigns the built‑in Azure Policy that audits whether Azure Key Vaults have soft delete enabled.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| policy_definition_id | ID of the policy definition | string | no |
| management_group_id | Display name of the management group where the policy will be assigned | string | yes |
| description | Description for the policy assignment | string | no |
| enforce | Whether to enforce the policy or just audit | bool | no |
| assignment_name | Name of the policy assignment | string | no |
| display_name | Display name for the policy assignment | string | no |

### Outputs

- `policy_assignment_id` – ID of the created policy assignment
- `policy_assignment_name` – Name of the created policy assignment
- `policy_assignment_display_name` – Display name of the created policy assignment


