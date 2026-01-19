# AKS Namespaces Module

This Terraform module creates Kubernetes namespaces in an Azure Kubernetes Service (AKS) cluster using the Kubernetes provider.

## Features

- **Namespace Creation**: Creates Kubernetes namespaces in AKS clusters
- **Conditional Creation**: Optional creation based on configuration flag
- **Terraform Managed**: Namespaces are managed by Terraform for lifecycle control

## Usage

```hcl
module "aks_namespaces" {
  source = "../../module/azure/aks-namespaces"

  create_custom_namespaces = true
  managed_namespaces = [
    "production",
    "staging",
    "development"
  ]
}
```

## Prerequisites

- AKS cluster must be provisioned and accessible
- Kubernetes provider must be configured with appropriate credentials
- Required provider: `kubernetes` or `hashicorp/kubernetes`

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| create_custom_namespaces | Whether to create custom namespaces | bool | no | false |
| managed_namespaces | List of namespace names to create | list(string) | no | [] |

## Outputs

This module does not currently export any outputs.

## Examples

### Create Multiple Namespaces

```hcl
module "aks_namespaces" {
  source = "../../module/azure/aks-namespaces"

  create_custom_namespaces = true
  managed_namespaces = [
    "app-prod",
    "app-staging",
    "monitoring",
    "logging"
  ]
}
```

### Disable Namespace Creation

```hcl
module "aks_namespaces" {
  source = "../../module/azure/aks-namespaces"

  create_custom_namespaces = false
  managed_namespaces = []
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| kubernetes | >= 2.0 |

## Notes

- Namespaces are created using `for_each` to ensure idempotency
- The module uses the Kubernetes provider to interact with the AKS cluster
- Ensure the Kubernetes provider is properly authenticated before using this module
- Namespaces created by this module are managed by Terraform and will be deleted if removed from configuration (unless protected by lifecycle rules)
