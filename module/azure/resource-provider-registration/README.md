# Azure Resource Provider Registration Module

This module registers Azure resource providers for a subscription.

## Usage

```hcl
module "resource_provider_registration" {
  source = "../../../../module/azure/resource-provider-registration"

  resource_providers = [
    "Microsoft.Compute",
    "Microsoft.Storage",
    "Microsoft.Network",
  ]
}
```

## Requirements

- Terraform >= 1.0
- azurerm provider >= 4.0

## Inputs

| Name | Description | Type | Required |
|------|-------------|------|----------|
| resource_providers | List of Azure resource provider names to register | `list(string)` | Yes |

## Outputs

| Name | Description |
|------|-------------|
| registered_providers | Map of registered resource providers with their status |

## Notes

- The module uses `for_each` to register multiple providers
- Resource providers are protected from deletion via `prevent_destroy` lifecycle rule
- Provider names must match the exact Azure resource provider namespace (case-sensitive)

