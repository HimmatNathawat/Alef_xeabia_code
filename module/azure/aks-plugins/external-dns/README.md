# External DNS AKS Plugin Module

This Terraform module deploys External DNS as a Helm chart in an Azure Kubernetes Service (AKS) cluster for automatic DNS record management.

## Features

- **Automatic DNS Management**: Automatically creates and manages DNS records for Kubernetes services and ingresses
- **Azure DNS Integration**: Native integration with Azure DNS zones
- **Managed Identity Support**: Secure authentication using Azure managed identities
- **Multiple DNS Providers**: Support for Azure, AWS, Google Cloud, and other DNS providers
- **Flexible Configuration**: Extensive configuration options for different use cases
- **Security**: RBAC, security contexts, and network policies
- **Monitoring**: Built-in metrics and health checks
- **High Availability**: Support for multiple replicas and pod disruption budgets

## Usage

```hcl
module "external_dns" {
  source = "../../module/azure/aks-plugins/external-dns"

  # Basic Configuration
  install_external_dns = true
  namespace = "kube-system"
  create_namespace = false

  # AKS Cluster Dependency
  aks_cluster_dependency = module.aks_cluster

  # Azure Configuration
  dns_provider = "azure"
  azure_resource_group = "rg-dns"
  azure_subscription_id = "your-subscription-id"
  azure_tenant_id = "your-tenant-id"
  azure_use_managed_identity = true
  azure_managed_identity_client_id = "your-managed-identity-client-id"

  # Domain Configuration
  domain_filters = ["example.com"]
  txt_owner_id = "external-dns"
  sources = ["service", "ingress"]
  policy = "upsert-only"

  # Resource Configuration
  replica_count = 2
  cpu_limit = "100m"
  memory_limit = "128Mi"
  cpu_request = "50m"
  memory_request = "64Mi"

  # Security Configuration
  rbac_create = true
  security_context_run_as_non_root = true
  security_context_run_as_user = 65534
  security_context_fs_group = 65534

  # Monitoring
  metrics_enabled = true
  service_monitor_enabled = true
  health_check_enabled = true

  # High Availability
  pdb_enabled = true
  pdb_min_available = 1

  tags = {
    Environment = "Production"
    Purpose     = "DNS Management"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| install_external_dns | Whether to install External DNS | bool | no |
| aks_cluster_dependency | AKS cluster dependency for module ordering | any | yes |
| dns_provider | DNS provider (azure, aws, google, etc.) | string | no |
| azure_resource_group | Azure resource group name | string | no |
| azure_subscription_id | Azure subscription ID | string | no |
| azure_tenant_id | Azure tenant ID | string | no |
| azure_use_managed_identity | Use Azure managed identity for authentication | bool | no |
| azure_managed_identity_client_id | Azure managed identity client ID | string | no |
| domain_filters | Domain filters for External DNS | list(string) | no |
| txt_owner_id | TXT record owner ID | string | no |
| sources | Sources to watch for DNS records | list(string) | no |
| policy | DNS record management policy | string | no |
| namespace | Kubernetes namespace for External DNS | string | no |
| create_namespace | Create namespace if it doesn't exist | bool | no |
| replica_count | Number of External DNS replicas | number | no |
| cpu_limit | CPU limit for External DNS | string | no |
| memory_limit | Memory limit for External DNS | string | no |
| cpu_request | CPU request for External DNS | string | no |
| memory_request | Memory request for External DNS | string | no |
| rbac_create | Create RBAC resources | bool | no |
| security_context_run_as_non_root | Run as non-root user in security context | bool | no |
| security_context_run_as_user | User ID for security context | number | no |
| security_context_fs_group | FS group for security context | number | no |
| metrics_enabled | Enable metrics | bool | no |
| service_monitor_enabled | Enable service monitor | bool | no |
| health_check_enabled | Enable health checks | bool | no |
| pdb_enabled | Enable pod disruption budget | bool | no |
| pdb_min_available | Minimum available pods | number | no |
| log_level | Log level for External DNS | string | no |
| log_format | Log format for External DNS | string | no |
| dry_run | Enable dry run mode | bool | no |
| debug_enabled | Enable debug mode | bool | no |
| verbose_enabled | Enable verbose mode | bool | no |
| sync_enabled | Enable sync | bool | no |
| sync_interval | Sync interval | string | no |
| sync_timeout | Sync timeout | string | no |
| tags | Tags to apply to resources | map(string) | no |

## Outputs

| Name | Description |
|------|-------------|
| external_dns_release_name | Name of the External DNS Helm release |
| external_dns_namespace | Namespace where External DNS is deployed |
| external_dns_service_account | Service account used by External DNS |
| external_dns_deployment | External DNS deployment details |

## Examples

### Basic External DNS

```hcl
module "basic_external_dns" {
  source = "../../module/azure/aks-plugins/external-dns"

  install_external_dns = true
  aks_cluster_dependency = module.aks_cluster

  dns_provider = "azure"
  azure_resource_group = "rg-dns"
  azure_subscription_id = "your-subscription-id"
  azure_tenant_id = "your-tenant-id"
  azure_use_managed_identity = true

  domain_filters = ["example.com"]
  txt_owner_id = "external-dns"
}
```

### External DNS with Multiple Domains

```hcl
module "multi_domain_external_dns" {
  source = "../../module/azure/aks-plugins/external-dns"

  install_external_dns = true
  aks_cluster_dependency = module.aks_cluster

  dns_provider = "azure"
  azure_resource_group = "rg-dns"
  azure_subscription_id = "your-subscription-id"
  azure_tenant_id = "your-tenant-id"
  azure_use_managed_identity = true

  domain_filters = ["example.com", "test.com", "dev.com"]
  txt_owner_id = "external-dns"
  sources = ["service", "ingress"]
  policy = "upsert-only"
}
```

### High Availability External DNS

```hcl
module "ha_external_dns" {
  source = "../../module/azure/aks-plugins/external-dns"

  install_external_dns = true
  aks_cluster_dependency = module.aks_cluster

  dns_provider = "azure"
  azure_resource_group = "rg-dns"
  azure_subscription_id = "your-subscription-id"
  azure_tenant_id = "your-tenant-id"
  azure_use_managed_identity = true

  domain_filters = ["example.com"]
  txt_owner_id = "external-dns"

  replica_count = 3
  pdb_enabled = true
  pdb_min_available = 2

  metrics_enabled = true
  service_monitor_enabled = true
  health_check_enabled = true
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |
| helm | >= 2.0 |
| kubernetes | >= 2.0 |

## Notes

- External DNS requires appropriate RBAC permissions to manage DNS records
- Azure managed identity must have DNS Zone Contributor role on the target DNS zones
- The module supports both dry-run and live modes for testing
- Health checks ensure the External DNS pods are running correctly
- Metrics enable monitoring and alerting for External DNS operations
- Pod disruption budgets provide high availability during updates
