## Audit: Resource location matches Resource Group location

Assigns the built‑in Azure Policy that audits resources to ensure their location matches that of the containing Resource Group.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| policy_assignment_name | Name of the policy assignment | string | no |
| policy_definition_id | ID of the policy definition | string | no |
| management_group_id | Management group ID where the policy will be assigned | string | yes |
| location | Locations for the policy assignment | list(string) | no |
| display_name | Display name for the policy assignment | string | no |
| description | Description for the policy assignment | string | no |
| enforce | Whether to enforce the policy or just audit | bool | no |
| parameters | Parameters for the policy assignment (JSON string) | string | no |
| enable_managed_identity | Whether to create a managed identity for the policy assignment | bool | no |

### Outputs

- `policy_assignment_id` – ID of the created policy assignment
- `policy_assignment_name` – Name of the created policy assignment
- `policy_assignment_display_name` – Display name of the created policy assignment


