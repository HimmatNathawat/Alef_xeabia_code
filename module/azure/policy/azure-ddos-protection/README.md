## Audit: Azure DDoS Protection should be enabled

Assigns the built‑in Azure Policy that audits whether Azure DDoS Protection is enabled for virtual networks at a Management Group scope.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| policy_definition_id | ID of the policy definition | string | no |
| management_group_id | Management group ID where the policy will be assigned | string | yes |
| description | Description for the policy assignment | string | no |
| enforce | Whether to enforce the policy or just audit | bool | no |
| assignment_name | Name of the policy assignment | string | no |
| display_name | Display name for the policy assignment | string | no |

### Outputs

- `policy_assignment_id` – ID of the created policy assignment
- `policy_assignment_name` – Name of the created policy assignment
- `policy_assignment_display_name` – Display name of the created policy assignment


