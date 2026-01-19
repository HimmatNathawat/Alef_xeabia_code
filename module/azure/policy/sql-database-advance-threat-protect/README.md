## SQL Database should have Advanced Threat Protection enabled

Assigns the built‑in Azure Policy that deploys Advanced Threat Protection for SQL Databases using DeployIfNotExists. Uses a system-assigned identity and a location.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| management_group_id | ID of the management group where the policy will be assigned | string | yes |
| assignment_name | Name of the policy assignment | string | no |
| assignment_display_name | Display name for the policy assignment | string | no |
| assignment_description | Description of the policy assignment | string | no |
| location | Location for the managed identity used by the policy assignment | string | no |

### Outputs

- `policy_definition_id` – ID of the built-in policy definition
- `policy_assignment_id` – ID of the policy assignment
- `policy_assignment_name` – Name of the policy assignment


