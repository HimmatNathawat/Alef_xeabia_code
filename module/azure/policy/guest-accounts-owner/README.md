## Guest accounts with owner permissions should be removed

Assigns the built‑in Azure Policy that audits guest accounts with Owner permissions and ensures they are removed.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| management_group_id | Display name of the management group where the policy will be assigned | string | yes |
| description | Description for the policy assignment | string | no |
| policy_definition_id | ID of the policy definition | string | no |
| enforce | Whether to enforce the policy or just audit | bool | no |
| assignment_name | Name of the policy assignment | string | no |
| display_name | Display name for the policy assignment | string | no |

### Outputs

- `policy_assignment_id` – ID of the created policy assignment
- `policy_assignment_name` – Name of the created policy assignment
- `policy_assignment_display_name` – Display name of the created policy assignment


