## SQL Database should have Transparent Data Encryption enabled

Assigns the built‑in Azure Policy that denies SQL databases that do not have Transparent Data Encryption (TDE) enabled.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| management_group_id | ID of the management group where the policy will be assigned | string | yes |
| assignment_name | Name of the policy assignment | string | no |
| assignment_display_name | Display name for the policy assignment | string | no |
| assignment_description | Description of the policy assignment | string | no |

### Outputs

- `policy_definition_id` – ID of the built-in policy definition
- `policy_assignment_id` – ID of the policy assignment
- `policy_assignment_name` – Name of the policy assignment


