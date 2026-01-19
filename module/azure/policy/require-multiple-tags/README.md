## Require Multiple Specific Tags (Custom)

Creates a custom policy that denies resources missing any of the required tags and assigns it at a Management Group scope.

### Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| policy_definition_name | Name of the custom policy definition | string | no |
| management_group_id | ID of the management group where the policy will be defined and assigned | string | yes |
| policy_display_name | Display name for the policy definition | string | no |
| policy_description | Description of the policy definition | string | no |
| assignment_name | Name of the policy assignment | string | no |
| assignment_display_name | Display name for the policy assignment | string | no |
| assignment_description | Description of the policy assignment | string | no |
| purpose_tag_name | Name of the Purpose tag | string | no |
| owner_tag_name | Name of the Owner tag | string | no |
| build_tag_name | Name of the Build tag | string | no |
| environment_tag_name | Name of the Environment tag | string | no |
| data_tag_name | Name of the Data tag | string | no |
| crown_jewel_tag_name | Name of the CrownJewel tag | string | no |
| bia_tag_name | Name of the BIA tag | string | no |
| created_tag_name | Name of the Created tag | string | no |

### Outputs

- `policy_definition_id` – ID of the custom policy definition
- `policy_assignment_id` – ID of the policy assignment
- `policy_assignment_name` – Name of the policy assignment


