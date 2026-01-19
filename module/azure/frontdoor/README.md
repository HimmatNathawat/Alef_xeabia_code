# Azure Front Door Module

This module creates a dynamic Azure Front Door configuration with support for multiple origin groups, origins, custom domains, routes, and security policies.

## Features

- **Dynamic Configuration**: All resources are created using dynamic blocks
- **Multiple Origins**: Support for multiple origin groups and origins
- **Custom Domains**: Support for multiple custom domains with managed certificates
- **Security Policies**: WAF policy integration for security
- **Flexible Routing**: Configurable routes with pattern matching
- **Lifecycle Management**: Configurable prevent_destroy settings

## Usage

### Basic Example

```hcl
module "frontdoor" {
  source = "../../../../module/azure/frontdoor"

  # Basic Configuration
  resource_group_name     = "rg-example"
  front_door_profile_name = "fd-example"
  front_door_sku_name     = "Premium_AzureFrontDoor"
  tags                    = local.tags

  # Origin Groups
  origin_groups = {
    main = {
      name = "main-origin-group"
      load_balancing = {
        sample_size                 = 4
        successful_samples_required = 2
      }
      health_probe = {
        path                = "/"
        request_type        = "GET"
        protocol            = "Http"
        interval_in_seconds = 100
      }
    }
  }

  # Origins
  origins = {
    main = {
      name                          = "main-origin"
      origin_group_key             = "main"
      host_name                    = "example.com"
      http_port                    = 80
      https_port                   = 443
      origin_host_header           = "example.com"
      priority                     = 1
      weight                       = 1000
      certificate_name_check_enabled = false
      enabled                      = true
    }
  }

  # Custom Domains
  custom_domains = {
    main = {
      name      = "main-custom-domain"
      host_name = "example.com"
    }
  }

  # Routes
  routes = {
    main = {
      name                          = "main-route"
      origin_group_key             = "main"
      origin_keys                  = ["main"]
      custom_domain_keys           = ["main"]
      supported_protocols          = ["Http", "Https"]
      patterns_to_match            = ["/*"]
      forwarding_protocol          = "MatchRequest"
      link_to_default_domain       = false
      https_redirect_enabled       = true
      enabled                      = true
    }
  }

  # Security Policies
  security_policies = {
    main = {
      name                = "main-security-policy"
      waf_policy_id       = module.waf_policy.waf_policy_id
      custom_domain_keys  = ["main"]
    }
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| resource_group_name | Name of the resource group | `string` | n/a | yes |
| front_door_profile_name | Name of the Front Door profile | `string` | n/a | yes |
| front_door_sku_name | SKU name for the Front Door profile | `string` | `"Premium_AzureFrontDoor"` | no |
| tags | Tags to apply to resources | `map(string)` | `{}` | no |
| origin_groups | Map of origin groups to create | `map(object)` | `{}` | no |
| origins | Map of origins to create | `map(object)` | `{}` | no |
| custom_domains | Map of custom domains to create | `map(object)` | `{}` | no |
| routes | Map of routes to create | `map(object)` | `{}` | no |
| security_policies | Map of security policies to create | `map(object)` | `{}` | no |
| endpoint | Front Door endpoint configuration | `object` | `{name = "endpoint", enabled = true}` | no |

## Outputs

| Name | Description |
|------|-------------|
| front_door_profile_id | ID of the Front Door profile |
| front_door_profile_name | Name of the Front Door profile |
| front_door_endpoint_id | ID of the Front Door endpoint |
| front_door_endpoint_name | Name of the Front Door endpoint |
| origin_groups | Map of created origin groups |
| origins | Map of created origins |
| custom_domains | Map of created custom domains |
| routes | Map of created routes |
| security_policies | Map of created security policies |
| front_door_hostname | Front Door hostname |

## Requirements

- Terraform >= 1.0
- AzureRM Provider >= 3.0

## Key Benefits

### 1. Dynamic Configuration
- **No Hardcoded Values**: All values are configurable through variables
- **Flexible Structure**: Easy to add/remove origins, domains, and routes
- **Reusable**: Same module can be used for different environments

### 2. Multiple Resource Support
- **Origin Groups**: Multiple origin groups with different load balancing rules
- **Origins**: Multiple origins per group with different configurations
- **Custom Domains**: Multiple custom domains with managed certificates
- **Routes**: Multiple routes with different patterns and configurations

### 3. Security Integration
- **WAF Policies**: Easy integration with WAF policies
- **Security Policies**: Multiple security policies for different domains
- **HTTPS Redirect**: Configurable HTTPS redirect for all routes

### 4. Lifecycle Management
- **Prevent Destroy**: Configurable prevent_destroy for all resources
- **Dependencies**: Proper dependency management between resources
- **Tags**: Consistent tagging across all resources

## Example: Multiple Environments

```hcl
# Development Environment
module "frontdoor_dev" {
  source = "../../../../module/azure/frontdoor"
  
  front_door_profile_name = "fd-dev"
  # ... other configuration
}

# Production Environment
module "frontdoor_prod" {
  source = "../../../../module/azure/frontdoor"
  
  front_door_profile_name = "fd-prod"
  # ... other configuration
}
```
