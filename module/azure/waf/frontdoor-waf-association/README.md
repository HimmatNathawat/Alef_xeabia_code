# Front Door WAF Association Module

This module creates a security policy association between an Azure Front Door profile and a WAF (Web Application Firewall) policy.

## Usage

```hcl
module "frontdoor_waf_association" {
  source = "../../../../module/azure/frontdoor-waf-association"

  security_policy_name      = "my-security-policy"
  cdn_frontdoor_profile_id  = azurerm_cdn_frontdoor_profile.main.id
  waf_policy_id             = module.waf_policy.waf_policy_id

  associations = [
    {
      custom_domain_ids = [
        azurerm_cdn_frontdoor_custom_domain.main["domain1"].id,
        azurerm_cdn_frontdoor_custom_domain.main["domain2"].id
      ]
      patterns_to_match = ["/*"]
    }
  ]

  tags = {
    Environment = "Production"
    Owner       = "DevOps"
  }
}
```

## Multiple Associations Example

If you need different patterns for different domains:

```hcl
module "frontdoor_waf_association" {
  source = "../../../../module/azure/frontdoor-waf-association"

  security_policy_name      = "my-security-policy"
  cdn_frontdoor_profile_id  = azurerm_cdn_frontdoor_profile.main.id
  waf_policy_id             = module.waf_policy.waf_policy_id

  associations = [
    {
      custom_domain_ids = [azurerm_cdn_frontdoor_custom_domain.main["api"].id]
      patterns_to_match = ["/api/*"]
    },
    {
      custom_domain_ids = [azurerm_cdn_frontdoor_custom_domain.main["web"].id]
      patterns_to_match = ["/*"]
    }
  ]
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| security_policy_name | Name of the security policy | `string` | n/a | yes |
| cdn_frontdoor_profile_id | The ID of the CDN Front Door Profile | `string` | n/a | yes |
| waf_policy_id | The ID of the WAF policy to associate | `string` | n/a | yes |
| associations | List of associations between WAF policy and custom domains | `list(object)` | `[]` | no |
| prevent_destroy | Prevent destruction of the security policy resource | `bool` | `false` | no |
| tags | Tags to apply to the security policy resource | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| security_policy_id | The ID of the Front Door security policy |
| security_policy_name | The name of the Front Door security policy |

