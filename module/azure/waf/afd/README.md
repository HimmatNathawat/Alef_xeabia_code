# Azure Front Door WAF Module

This module creates an Azure CDN Front Door Web Application Firewall (WAF) policy with managed and custom rules.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_cdn_frontdoor_firewall_policy**: Creates the Front Door WAF policy with:
  - Premium Azure Front Door SKU
  - Microsoft Default Rule Set protection
  - Microsoft Bot Manager Rule Set
  - Custom rules for:
    - Blocking known malicious IPs
    - Geographic blocking
    - Rate limiting
    - Request method restrictions
    - IP reputation blocking

Key features:

- DDoS protection
- Bot management
- Geographic filtering
- IP-based blocking and rate limiting
- Request method filtering
- Prevention mode for active blocking

## Input Variables

| Name | Description | Type | Required |
|---|---|---|---|
| `waf_policy_name` | Name of the WAF policy | string | yes |
| `resource_group_name` | The name of the resource group | string | yes |
| `tags` | Tags to apply to resources | map(string) | no (default: {}) |
| `malicious_ips_list` | List of known malicious IP addresses to block | list(string) | no (default: []) |
| `nat_gateway_ips` | Production NAT gateway IP addresses | list(string) | no (has defaults) |
| `unknown_ips_rate_limit` | Rate limit threshold for unknown IPs | number | no (default: 5000) |
| `allowed_pusher_key` | Allowed Pusher webhook key | string | no (has default) |

### `variables.tf`

Defines input variables:

- **waf_policy_name**: Name of the WAF policy
- **resource_group_name**: Resource group name
- **malicious_ips_list**: List of IPs to block
- **blocked_countries**: List of country codes to block
- **rate_limit_threshold**: Requests per minute threshold
- **allowed_methods**: List of allowed HTTP methods
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **waf_policy_id**: The ID of the WAF policy
- **waf_policy_name**: The name of the WAF policy
