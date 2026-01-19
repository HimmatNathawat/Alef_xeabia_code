# Azure Application Gateway Module

This Terraform module creates an Azure Application Gateway with WAF capabilities, public IP, and comprehensive configuration options.

## Features

- **Multiple SKU Support**: Standard_v2 and WAF_v2 tiers
- **Auto-scaling**: Configurable auto-scaling based on traffic
- **SSL/TLS Termination**: Support for SSL certificates from Key Vault
- **WAF Protection**: Web Application Firewall with inline and external policy support
- **HTTP to HTTPS Redirection**: Automatic redirection configuration
- **Health Probes**: Configurable health monitoring
- **Availability Zones**: Zone redundancy support
- **Managed Identity**: Optional managed identity for Key Vault access

## Usage

```hcl
module "application_gateway" {
  source = "../../module/azure/appgateway"

  # Basic Configuration
  name_prefix         = "agw-example"
  resource_group_name = "rg-example"
  location           = "East US"
  subnet_id          = azurerm_subnet.example.id

  # SKU Configuration
  sku_name = "Standard_v2"
  sku_tier = "Standard_v2"

  # Auto-scaling
  autoscale_configuration = {
    min_capacity = 2
    max_capacity = 10
  }

  # Backend Configuration
  backend_fqdns = ["backend1.example.com", "backend2.example.com"]
  backend_port  = 80

  # SSL Configuration
  ssl_certificate_name = "example-com"
  key_vault_secret_id  = "https://kv-example.vault.azure.net/secrets/example-com"

  # WAF Configuration
  waf_policy_enabled = true
  waf_policy_id      = azurerm_web_application_firewall_policy.example.id

  # Network Configuration
  availability_zones_enabled = true
  availability_zones         = ["1", "2"]
  public_ip_allocation_method = "Static"
  public_ip_sku              = "Standard"

  # Health Probe
  health_probe_enabled = true
  health_probe_path    = "/health"

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| name_prefix | Prefix for resource names | string | yes |
| resource_group_name | Resource group name | string | yes |
| location | Azure region | string | yes |
| subnet_id | Subnet ID for Application Gateway | string | yes |
| sku_name | SKU name for Application Gateway | string | no |
| sku_tier | SKU tier for Application Gateway | string | no |
| capacity | Number of instances for Application Gateway (only used when autoscale is not configured) | number | no |
| autoscale_configuration | Auto-scaling configuration for Application Gateway | object | no |
| backend_fqdns | List of backend FQDNs | list(string) | no |
| backend_ip_addresses | List of backend IP addresses | list(string) | no |
| backend_port | Backend port | number | no |
| backend_protocol | Backend protocol | string | no |
| cookie_based_affinity | Cookie based affinity | string | no |
| request_timeout | Request timeout in seconds | number | no |
| ssl_certificate_name | Name of SSL certificate (must be stored in Key Vault) | string | no |
| key_vault_secret_id | Key Vault secret ID for SSL certificate (required for HTTPS) | string | no |
| enable_http_to_https_redirect | Enable HTTP to HTTPS redirection (permanent redirect) | bool | no |
| redirect_type_http_to_https | Redirect type for HTTP to HTTPS (Permanent or Temporary) | string | no |
| health_probe_enabled | Enable health probe | bool | no |
| health_probe_protocol | Health probe protocol | string | no |
| health_probe_host | Health probe host | string | no |
| health_probe_path | Health probe path | string | no |
| health_probe_interval | Health probe interval in seconds | number | no |
| health_probe_timeout | Health probe timeout in seconds | number | no |
| health_probe_unhealthy_threshold | Health probe unhealthy threshold | number | no |
| waf_enabled | Enable WAF (inline WAF disabled by default, prefer external policy) | bool | no |
| waf_firewall_mode | WAF firewall mode (Detection/Prevention) - only used for inline WAF | string | no |
| waf_rule_set_version | WAF rule set version (only used for inline WAF) | string | no |
| waf_managed_rules_enabled | Enable managed WAF rules for inline WAF (disabled by default) | bool | no |
| waf_file_upload_limit_mb | WAF file upload limit in MB (only used for inline WAF) | number | no |
| waf_max_request_body_size_kb | WAF max request body size in KB (only used for inline WAF) | number | no |
| waf_disabled_rule_groups | List of WAF rule groups to disable (only used for inline WAF) | list(object) | no |
| waf_exclusions | List of WAF exclusions (only used for inline WAF) | list(object) | no |
| waf_custom_rules | List of custom WAF rules (only used for inline WAF) | list(object) | no |
| waf_policy_id | ID of external WAF policy to use (preferred over inline WAF) | string | no |
| waf_policy_enabled | Enable WAF policy instead of inline WAF configuration (recommended) | bool | no |
| tags | Tags to apply | map(string) | no |
| managed_identity_enabled | Enable managed identity | bool | no |
| user_assigned_identity_ids | List of User Assigned Identity IDs to assign to the Application Gateway | list(string) | no |
| availability_zones_enabled | Enable availability zones | bool | no |
| availability_zones | List of availability zones | list(string) | no |
| public_ip_allocation_method | Allocation method for Public IP (Static or Dynamic) | string | no |
| public_ip_sku | SKU for Public IP (Basic or Standard) | string | no |

## Outputs

| Name | Description |
|------|-------------|
| application_gateway_id | The ID of the Application Gateway |
| application_gateway_name | The name of the Application Gateway |
| public_ip_address | The public IP address |
| public_ip_fqdn | The FQDN of the public IP |
| backend_pool_ids | IDs of backend pools |

## Examples

### Basic Application Gateway

```hcl
module "basic_app_gateway" {
  source = "../../module/azure/appgateway"

  name_prefix         = "agw-basic"
  resource_group_name = "rg-example"
  location           = "East US"
  subnet_id          = azurerm_subnet.example.id

  backend_fqdns = ["backend.example.com"]
  backend_port  = 80
}
```

### Application Gateway with WAF

```hcl
module "waf_app_gateway" {
  source = "../../module/azure/appgateway"

  name_prefix         = "agw-waf"
  resource_group_name = "rg-example"
  location           = "East US"
  subnet_id          = azurerm_subnet.example.id

  sku_name = "WAF_v2"
  sku_tier = "WAF_v2"

  waf_policy_enabled = true
  waf_policy_id      = azurerm_web_application_firewall_policy.example.id

  backend_fqdns = ["backend.example.com"]
  backend_port  = 80
}
```

### Application Gateway with SSL

```hcl
module "ssl_app_gateway" {
  source = "../../module/azure/appgateway"

  name_prefix         = "agw-ssl"
  resource_group_name = "rg-example"
  location           = "East US"
  subnet_id          = azurerm_subnet.example.id

  backend_fqdns = ["backend.example.com"]
  backend_port  = 443

  ssl_certificate_name = "example-com"
  key_vault_secret_id  = "https://kv-example.vault.azure.net/secrets/example-com"

  enable_http_to_https_redirect = true
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- The module supports both inline WAF and external WAF policies
- External WAF policies are recommended over inline WAF configuration
- SSL certificates must be stored in Azure Key Vault
- Auto-scaling requires Standard_v2 or WAF_v2 SKU
- Availability zones provide high availability and fault tolerance
