# Public DNS Delegation Module

This Terraform module creates NS (Name Server) records in a parent DNS zone to delegate a child DNS zone. This is used when you have a child DNS zone (e.g., `nprd.example.com`) and need to create NS records in the parent zone (e.g., `example.com`) to delegate DNS resolution to the child zone's name servers.

## Features

- **DNS Delegation**: Creates NS records in parent zone for child zone delegation
- **Simple Configuration**: Minimal configuration required
- **Flexible TTL**: Configurable TTL for the NS record
- **Tagging Support**: Apply tags to the NS record

## Usage

```hcl
module "dns_delegation" {
  source = "../../module/azure/public-dns-delegation"

  parent_zone_name          = "example.com"
  parent_resource_group_name = "rg-dns-parent"
  record_name               = "nprd"
  name_servers              = [
    "ns1-01.azure-dns.com",
    "ns2-01.azure-dns.net",
    "ns3-01.azure-dns.org",
    "ns4-01.azure-dns.info"
  ]
  ttl                       = 3600

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| parent_zone_name | Parent DNS zone name where NS record will be created | string | yes | - |
| parent_resource_group_name | Resource group name of the parent DNS zone | string | yes | - |
| record_name | NS record name (typically child zone label, e.g., 'nprd') | string | yes | - |
| name_servers | List of name server FQDNs for the child zone | list(string) | yes | - |
| ttl | TTL for the NS record | number | no | 3600 |
| tags | Tags to apply to the NS record | map(string) | no | {} |

## Outputs

| Name | Description |
|------|-------------|
| ns_record_id | ID of the NS delegation record |
| ns_record_name | Name of the NS delegation record |

## Examples

### Basic DNS Delegation

```hcl
module "dns_delegation" {
  source = "../../module/azure/public-dns-delegation"

  parent_zone_name          = "example.com"
  parent_resource_group_name = azurerm_resource_group.dns.name
  record_name               = "nprd"
  name_servers              = [
    "ns1-01.azure-dns.com",
    "ns2-01.azure-dns.net",
    "ns3-01.azure-dns.org",
    "ns4-01.azure-dns.info"
  ]
}
```

### Delegation with Custom TTL

```hcl
module "dns_delegation" {
  source = "../../module/azure/public-dns-delegation"

  parent_zone_name          = "example.com"
  parent_resource_group_name = azurerm_resource_group.dns.name
  record_name               = "staging"
  name_servers              = [
    "ns1-02.azure-dns.com",
    "ns2-02.azure-dns.net",
    "ns3-02.azure-dns.org",
    "ns4-02.azure-dns.info"
  ]
  ttl                       = 1800
}
```

### Multiple Delegations

```hcl
# Production delegation
module "dns_delegation_prod" {
  source = "../../module/azure/public-dns-delegation"

  parent_zone_name          = "example.com"
  parent_resource_group_name = azurerm_resource_group.dns.name
  record_name               = "prod"
  name_servers              = var.prod_name_servers
}

# Staging delegation
module "dns_delegation_staging" {
  source = "../../module/azure/public-dns-delegation"

  parent_zone_name          = "example.com"
  parent_resource_group_name = azurerm_resource_group.dns.name
  record_name               = "staging"
  name_servers              = var.staging_name_servers
}
```

### Using Child Zone Name Servers

```hcl
# First, get name servers from child zone
data "azurerm_dns_zone" "child" {
  name                = "nprd.example.com"
  resource_group_name = "rg-dns-child"
}

# Then create delegation in parent zone
module "dns_delegation" {
  source = "../../module/azure/public-dns-delegation"

  parent_zone_name          = "example.com"
  parent_resource_group_name = azurerm_resource_group.dns.name
  record_name               = "nprd"
  name_servers              = data.azurerm_dns_zone.child.name_servers
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- The parent DNS zone must exist before creating the delegation
- The record name should match the child zone label (e.g., "nprd" for "nprd.example.com")
- Name servers are typically obtained from the child zone's name_servers output
- Azure DNS automatically provides 4 name servers for each zone
- TTL of 3600 seconds (1 hour) is common for NS records
- The NS record creates a delegation that routes DNS queries for the child domain to the specified name servers
- This module is typically used in conjunction with the public-dns module for the child zone
- Ensure the parent zone and child zone are in the same subscription or have proper permissions
