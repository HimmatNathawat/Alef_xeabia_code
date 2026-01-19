## Allowed Locations Policy Assignment

Assigns the built‑in Azure Policy "Allowed locations" at a Management Group scope to restrict resource deployment regions.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| assignment_name | Name of the policy assignment | string | no |
| management_group_id | ID of the management group where the policy will be assigned | string | yes |
| display_name | Display name for the policy assignment | string | no |
| description | Description of the policy assignment | string | no |
| allowed_locations | List of allowed locations for resources | list(string) | no |

### Outputs

- `policy_definition_id` – ID of the allowed locations policy definition
- `policy_assignment_id` – ID of the policy assignment
- `policy_assignment_name` – Name of the policy assignment


