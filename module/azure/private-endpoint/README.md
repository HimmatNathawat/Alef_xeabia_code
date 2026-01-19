# Private Endpoint Module

This module creates Azure Private Endpoints for secure connectivity to Azure services over a private network.

## Files

### `main.tf`

Contains the main resource definition:

- **azurerm_private_endpoint**: Creates private endpoints (supports multiple endpoints via for_each) with:
  - Private service connection configuration
  - Subnet association
  - Optional private DNS zone group for DNS resolution
  - Target resource configuration

Key features:

- Support for multiple private endpoints in a single call
- Automatic DNS integration via DNS zone groups
- Secure connectivity to Azure PaaS services
- Network isolation

### `variables.tf`

Defines input variables:

- **endpoints**: Map of endpoint configurations with:
  - **endpoint_name**: Name of the endpoint
  - **connection_name**: Connection name
  - **subresource_name**: Subresource name (e.g., blob, queue, table)
  - **dns_zone_group**: DNS zone group configuration (optional):
    - **group_name**: Group name
    - **dns_zone_id**: DNS zone ID
- **target_resource_id**: ID of the target resource (e.g., storage account)
- **resource_group_name**: Resource group name
- **location**: Azure region
- **subnet_id**: Subnet ID for the endpoint
- **tags**: Tags to apply

### `outputs.tf`

Exports the following values:

- **private_endpoint_ids**: IDs of the created private endpoints
- **private_endpoint_ips**: Private IP addresses of the endpoints
- **private_endpoint_fqdns**: FQDNs of the private endpoints (if DNS zones configured)
