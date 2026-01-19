## SQL servers should have auditing enabled

Assigns the built‑in Azure Policy that deploys SQL Server auditing with DeployIfNotExists. Requires a system-assigned identity, a location, and the Resource Group holding the storage accounts used by auditing.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| management_group_id | ID of the management group where the policy will be assigned | string | yes |
| assignment_name | Name of the policy assignment | string | no |
| assignment_display_name | Display name for the policy assignment | string | no |
| assignment_description | Description of the policy assignment | string | no |
| storage_accounts_resource_group | Resource group name for storage accounts used by SQL server auditing | string | yes |
| location | Location for the managed identity used by the policy assignment | string | no |

### Outputs

- `policy_definition_id` – ID of the built-in policy definition
- `policy_assignment_id` – ID of the policy assignment
- `policy_assignment_name` – Name of the policy assignment


