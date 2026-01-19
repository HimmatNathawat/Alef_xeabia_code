# Web Application Firewall Policy Module

This module creates an Azure Web Application Firewall (WAF) policy for Application Gateway with managed rules and custom rules.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_web_application_firewall_policy**: Creates the WAF policy with:
  - Policy settings (enabled/disabled, mode, request body check, file upload limits)
  - Managed rules (OWASP rule sets)
  - Custom rules with match conditions
  - Rule exclusions
  - Configurable rule groups and exclusions

Key features:

- Prevention and detection modes
- OWASP protection rules
- Custom rule definitions
- File upload size limits
- Request body inspection
- Rule group disabling and exclusions

## Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| `policy_name` | Name of the WAF policy | string | yes |
| `resource_group_name` | Name of the resource group | string | yes |
| `location` | Azure region where the WAF policy will be created | string | yes |
| `policy_enabled` | Enable the WAF policy | bool | no (default: true) |
| `policy_mode` | WAF policy mode (Detection or Prevention) | string | no (default: "Prevention") |
| `request_body_check` | Enable request body check | bool | no (default: true) |
| `file_upload_limit_mb` | File upload limit in MB | number | no (default: 100) |
| `max_file_upload_mb` | Maximum file upload size in MB | number | no (default: 100) |
| `managed_rule_set_type` | Type of managed rule set (OWASP or Microsoft_DefaultRuleSet) | string | no (default: "OWASP") |
| `managed_rule_set_version` | Version of managed rule set | string | no (default: "3.2") |
| `disabled_rule_groups` | List of rule groups to disable | list(object) | no (default: []) |
| `custom_rules` | List of custom WAF rules | list(object) | no (default: []) |
| `tags` | Tags to apply | map(string) | no (default: {}) |

### `variables.tf`

Defines comprehensive input variables:

- **policy_name**: Name of the WAF policy
- **resource_group_name**: Resource group name
- **location**: Azure region
- **policy_enabled**: Enable the policy
- **policy_mode**: Mode (Prevention or Detection)
- **request_body_check**: Enable request body inspection
- **file_upload_limit_mb**: File upload size limit
- **managed_rule_set_type**: Type of managed rule set (OWASP, Microsoft)
- **managed_rule_set_version**: Version of the rule set
- **disabled_rule_groups**: List of rule groups to disable
- **custom_rules**: List of custom rules with:
  - **name**: Rule name
  - **priority**: Rule priority
  - **rule_type**: Rule type (MatchRule, RateLimitRule)
  - **action**: Action (Allow, Block, Log)
  - **match_conditions**: Match condition configurations
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **waf_policy_id**: The ID of the WAF policy
- **waf_policy_name**: The name of the WAF policy
