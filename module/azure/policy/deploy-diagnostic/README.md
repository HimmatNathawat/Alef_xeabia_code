## Deploy Network Watcher if not exists

Creates a custom DeployIfNotExists policy to deploy `Microsoft.Network/networkWatchers` where missing, and assigns it at a Management Group scope with a managed identity.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| management_group_id | Display name of the management group where the policy will be assigned | string | yes |
| policy_definition_name | Name of the policy definition | string | no |
| policy_type | Type of the policy definition | string | no |
| mode | Mode of the policy definition | string | no |
| policy_display_name | Display name for the policy definition | string | no |
| policy_rule | Policy rule in JSON format | string | no |
| metadata | Metadata for the policy definition | string | no |
| assignment_name | Name of the policy assignment | string | no |
| assignment_display_name | Display name for the policy assignment | string | no |
| assignment_description | Description for the policy assignment | string | no |
| identity_type | Type of managed identity for the policy assignment | string | no |
| display_name | Display name for the policy assignment | string | no |
| description | Description for the policy assignment | string | no |
| enforce | Whether to enforce the policy or just audit | bool | no |
| location | Locations for the policy assignment | list(string) | no |

### Outputs

- `policy_assignment_id` – ID of the created policy assignment
- `policy_assignment_name` – Name of the created policy assignment
- `policy_assignment_display_name` – Display name of the created policy assignment


