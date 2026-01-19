## Audit: Email notification for high severity alerts

Assigns the built‑in Azure Policy to audit whether email notification for high severity alerts is enabled for subscription owners.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| management_group_id | Display name of the management group where the policy will be assigned | string | yes |
| assignment_name | Name of the policy assignment | string | no |
| policy_definition_id | ID of the policy definition | string | no |
| display_name | Display name for the policy assignment | string | no |
| enforce | Whether to enforce the policy or just audit | bool | no |
| parameters | Parameters for the policy assignment in JSON format | string | no |
| description | Description for the policy assignment | string | no |

### Outputs

- `policy_assignment_id` – ID of the created policy assignment
- `policy_assignment_name` – Name of the created policy assignment
- `policy_assignment_display_name` – Display name of the created policy assignment


