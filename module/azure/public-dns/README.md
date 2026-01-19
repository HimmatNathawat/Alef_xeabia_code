# Public DNS Zone Module

This Terraform module creates an Azure Public DNS zone with support for multiple DNS record types including A, AAAA, CNAME, MX, NS, PTR, SRV, TXT, and CAA records.

## Features

- **DNS Zone Creation**: Creates public DNS zones in Azure
- **Multiple Record Types**: Support for all common DNS record types
- **SOA Record Configuration**: Optional custom SOA record configuration
- **Bulk Record Creation**: Create multiple records of each type using maps
- **Flexible TTL**: Configurable TTL for each record
- **Tagging Support**: Apply tags to DNS zones and records

## Usage

```hcl
module "public_dns" {
  source = "../../module/azure/public-dns"

  dns_zone_name       = "example.com"
  resource_group_name = "rg-dns"

  # A Records
  a_records = {
    "www" = {
      ttl     = 3600
      records = ["10.0.0.1", "10.0.0.2"]
    }
    "api" = {
      ttl     = 3600
      records = ["10.0.0.3"]
    }
  }

  # CNAME Records
  cname_records = {
    "mail" = {
      ttl    = 3600
      record = "mail.example.com"
    }
  }

  # MX Records
  mx_records = {
    "@" = {
      ttl = 3600
      records = [
        {
          preference = 10
          exchange   = "mail1.example.com"
        },
        {
          preference = 20
          exchange   = "mail2.example.com"
        }
      ]
    }
  }

  # TXT Records
  txt_records = {
    "@" = {
      ttl     = 3600
      records = ["v=spf1 include:spf.example.com -all"]
    }
  }

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| dns_zone_name | The name of the DNS zone. Must be a valid domain name | string | yes | - |
| resource_group_name | The name of the resource group in which to create the DNS zone | string | yes | - |
| enable_soa_records | Enable custom SOA records for DNS zones | bool | no | false |
| soa_email | Email address for SOA record (used when enable_soa_records is true) | string | no | "admin@example.com" |
| a_records | Map of A records to create | map(object) | no | {} |
| aaaa_records | Map of AAAA (IPv6) records to create | map(object) | no | {} |
| caa_records | Map of CAA records to create | map(object) | no | {} |
| cname_records | Map of CNAME records to create | map(object) | no | {} |
| mx_records | Map of MX records to create | map(object) | no | {} |
| ns_records | Map of NS records to create | map(object) | no | {} |
| ptr_records | Map of PTR records to create | map(object) | no | {} |
| srv_records | Map of SRV records to create | map(object) | no | {} |
| txt_records | Map of TXT records to create | map(object) | no | {} |
| tags | A mapping of tags to assign to the resource | map(string) | no | {} |

### Record Type Objects

**A/AAAA Records:**
- `ttl`: Time to live in seconds (number)
- `records`: List of IP addresses (list(string))

**CNAME Records:**
- `ttl`: Time to live in seconds (number)
- `record`: CNAME target (string)

**MX Records:**
- `ttl`: Time to live in seconds (number)
- `records`: List of MX record objects with:
  - `preference`: Mail server preference (number)
  - `exchange`: Mail server hostname (string)

**TXT Records:**
- `ttl`: Time to live in seconds (number)
- `records`: List of text strings (list(string))

**SRV Records:**
- `ttl`: Time to live in seconds (number)
- `records`: List of SRV record objects with:
  - `priority`: Priority value (number)
  - `weight`: Weight value (number)
  - `port`: Port number (number)
  - `target`: Target hostname (string)

**CAA Records:**
- `ttl`: Time to live in seconds (number)
- `records`: List of CAA record objects with:
  - `flags`: Flags value (number)
  - `tag`: Tag (string, e.g., "issue", "issuewild", "iodef")
  - `value`: Value (string)

**NS Records:**
- `ttl`: Time to live in seconds (number)
- `records`: List of name server hostnames (list(string))

**PTR Records:**
- `ttl`: Time to live in seconds (number)
- `records`: List of PTR target hostnames (list(string))

## Outputs

| Name | Description |
|------|-------------|
| dns_zone_id | The DNS Zone ID |
| dns_zone_name | The DNS Zone name |
| name_servers | A list of values that make up the NS record for the zone |
| max_number_of_record_sets | Maximum number of record sets that can be created in this DNS zone |
| number_of_record_sets | The number of record sets currently in the DNS zone |
| a_record_fqdns | Map of A record names to their FQDNs |
| aaaa_record_fqdns | Map of AAAA record names to their FQDNs |
| cname_record_fqdns | Map of CNAME record names to their FQDNs |
| mx_record_fqdns | Map of MX record names to their FQDNs |
| txt_record_fqdns | Map of TXT record names to their FQDNs |

## Examples

### Basic DNS Zone

```hcl
module "public_dns" {
  source = "../../module/azure/public-dns"

  dns_zone_name       = "example.com"
  resource_group_name = azurerm_resource_group.dns.name
}
```

### DNS Zone with A Records

```hcl
module "public_dns" {
  source = "../../module/azure/public-dns"

  dns_zone_name       = "example.com"
  resource_group_name = azurerm_resource_group.dns.name

  a_records = {
    "www" = {
      ttl     = 300
      records = ["10.0.0.1"]
    }
    "api" = {
      ttl     = 300
      records = ["10.0.0.2"]
    }
  }
}
```

### Complete DNS Configuration

```hcl
module "public_dns" {
  source = "../../module/azure/public-dns"

  dns_zone_name       = "example.com"
  resource_group_name = azurerm_resource_group.dns.name

  # A Records
  a_records = {
    "www" = {
      ttl     = 3600
      records = ["10.0.0.1", "10.0.0.2"]
    }
  }

  # AAAA Records (IPv6)
  aaaa_records = {
    "www" = {
      ttl     = 3600
      records = ["2001:db8::1"]
    }
  }

  # CNAME Records
  cname_records = {
    "www" = {
      ttl    = 3600
      record = "example.com"
    }
  }

  # MX Records
  mx_records = {
    "@" = {
      ttl = 3600
      records = [
        {
          preference = 10
          exchange   = "mail1.example.com"
        }
      ]
    }
  }

  # TXT Records (SPF, DKIM, etc.)
  txt_records = {
    "@" = {
      ttl     = 3600
      records = ["v=spf1 include:_spf.example.com -all"]
    }
    "_dmarc" = {
      ttl     = 3600
      records = ["v=DMARC1; p=reject; rua=mailto:dmarc@example.com"]
    }
  }

  # SRV Records
  srv_records = {
    "_sip._tcp" = {
      ttl = 3600
      records = [
        {
          priority = 10
          weight   = 60
          port     = 5060
          target   = "sip.example.com"
        }
      ]
    }
  }

  # CAA Records
  caa_records = {
    "@" = {
      ttl = 3600
      records = [
        {
          flags = 0
          tag   = "issue"
          value = "letsencrypt.org"
        }
      ]
    }
  }
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- DNS zone names must be valid domain names
- Use "@" as the record name for root domain records
- TTL values are in seconds (common values: 300, 3600, 86400)
- Multiple records of the same type can be created using the map structure
- Name servers are automatically assigned by Azure and provided in outputs
- SOA records are managed by Azure by default but can be customized
- Record names are relative to the zone (e.g., "www" becomes "www.example.com")
- The module uses `for_each` for efficient record management
- FQDNs are automatically generated and available in outputs
