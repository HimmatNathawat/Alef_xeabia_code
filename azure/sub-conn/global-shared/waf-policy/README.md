# WAF Policy Configuration

This module manages Azure Front Door Web Application Firewall (WAF) policies for production environments.

## Overview

This configuration creates and manages multiple WAF policies using a reusable module pattern. All configuration values are externalized through variables for maintainability and flexibility.

## Structure

- `variables.tf` - All configurable parameters
- `main.tf` - Main configuration and module calls
- `outputs.tf` - Output values for downstream resources

## Usage

### Default Configuration

The default configuration creates two WAF policies:
- `gcc-fd-waf-policy` - Main GCC WAF policy
- `schools-fd-waf-policy` - Schools WAF policy

Both policies are configured in Detection mode with custom rules enabled via `additional_custom_rules`.

### Customization

To customize the configuration, you can:

1. **Override default variables** using `terraform.tfvars`:

```hcl
waf_mode = "Prevention"
resource_group_name = "my-resource-group"

waf_policies = {
  main = {
    name = "custom-main-waf-policy"
    mode = "Prevention"
  }
}

enable_builtin_rules = {
  block_known_malicious_ips = true
  block_yemen              = true
  # ... other rules
}
```

2. **Modify NAT Gateway IPs**:

```hcl
nat_gateway_ips = [
  "40.123.224.158/32",
  "3.67.143.87/32",
  # ... add more IPs
]
```

3. **Configure Rate Limits**:

```hcl
rate_limit_nat_gateways = {
  enabled             = true
  threshold           = 10000
  duration_in_minutes = 10
}

rate_limit_unknown_ips = {
  enabled             = true
  threshold           = 3000
  duration_in_minutes = 5
}
```

## Variables

### Main Configuration

- `resource_group_name` - Azure resource group name (default: "global-shared")
- `waf_mode` - WAF mode: "Detection" or "Prevention" (default: "Detection")
- `tags` - Resource tags map

### WAF Policies

- `waf_policies` - Map of WAF policies to create. Each entry has:
  - `name` - Policy name (required)
  - `mode` - Policy mode (optional, defaults to `waf_mode`)

### Network Configuration

- `nat_gateway_ips` - List of NAT gateway IP addresses
- `rate_limit_nat_gateways` - Rate limiting configuration for NAT gateways
- `rate_limit_unknown_ips` - Rate limiting configuration for unknown IPs

### Security Configuration

- `pusher_key` - Pusher webhook authentication key (sensitive)
- `enable_builtin_rules` - Object controlling built-in rule enablement

## Outputs

- `waf_policy_ids` - Map of created WAF policy IDs
- `waf_policy_names` - Map of created WAF policy names

## Custom Rules

The configuration includes comprehensive custom rules:

1. **Block Rules** - Block Yemen, Axios user agent, Python requests
2. **Rate Limit Rules** - Rate limiting for NAT gateways and unknown IPs
3. **Allow Rules** - Allow oversized API results, GraphQL, MathXML, etc.
4. **NAT Gateway Rules** - Allow trusted NAT gateway IPs
5. **Pusher Rules** - Observe Pusher webhooks with authentication

## Production Best Practices

1. **Use variables** - Never hardcode values in `main.tf`
2. **Use tfvars** - Store environment-specific values in `terraform.tfvars`
3. **Version control** - Commit `terraform.tfvars.example` but not actual secrets
4. **Mode selection** - Start with "Detection" mode, then move to "Prevention"
5. **Monitor rules** - Regularly review and update custom rules based on logs

