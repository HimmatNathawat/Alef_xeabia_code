# Azure Bastion Module

This Terraform module creates an Azure Bastion Host, which provides secure and seamless RDP/SSH connectivity to your virtual machines without exposing them to the public internet.

## Features

- **Secure Access**: Provides secure RDP/SSH access to VMs without public IPs
- **Subnet Management**: Optionally creates the required AzureBastionSubnet
- **Multiple SKUs**: Supports Basic, Standard, and Premium SKUs
- **Feature Configuration**: Configurable copy/paste, file copy, shareable links, and tunneling
- **Scale Units**: Configurable scale units for Standard and Premium SKUs
- **Public IP**: Automatically creates and associates a Standard SKU public IP

## Usage

```hcl
module "bastion" {
  source = "../../module/azure/bastion"

  bastion_name         = "bastion-prod"
  resource_group_name  = "rg-network"
  location            = "East US"
  virtual_network_name = "vnet-prod"
  subnet_cidr         = "10.0.1.0/26"
  sku                 = "Standard"
  
  copy_paste_enabled     = true
  file_copy_enabled      = true
  shareable_link_enabled = false
  tunneling_enabled      = false
  scale_units            = 2

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| bastion_name | Name of the Bastion host | string | yes | - |
| resource_group_name | Name of the resource group | string | yes | - |
| location | Azure region where the resource should be deployed | string | yes | - |
| create_subnet | Whether to create a new subnet for the Bastion host | bool | no | true |
| virtual_network_name | Name of the virtual network where the Bastion subnet will be created | string | no | "" |
| subnet_cidr | Address prefix for the Bastion subnet | string | no | "10.0.1.0/26" |
| subnet_id | Existing subnet ID for the Bastion host. Required if create_subnet is false | string | no | "" |
| public_ip_name | Name of the public IP for the Bastion host | string | no | "" |
| sku | SKU of the Bastion host. Accepted values are Basic, Standard, and Premium | string | no | "Standard" |
| copy_paste_enabled | Is copy/paste enabled for the Bastion host | bool | no | true |
| file_copy_enabled | Is file copy enabled for the Bastion host. Available with Premium SKU only | bool | no | true |
| shareable_link_enabled | Is shareable link enabled for the Bastion host. Only available with Premium SKU | bool | no | false |
| tunneling_enabled | Is tunneling enabled for the Bastion host. Only available with Premium SKU | bool | no | false |
| scale_units | The number of scale units with which to provision the Bastion Host | number | no | 2 |
| tags | Map of tags to assign to the resources | map(string) | no | {} |

## Outputs

| Name | Description |
|------|-------------|
| bastion_id | The ID of the Bastion Host |
| bastion_name | The name of the Bastion Host |
| public_ip_id | The ID of the Public IP used for the Bastion Host |
| public_ip_address | The public IP address of the Bastion Host |
| subnet_id | The ID of the subnet created for the Bastion Host |

## Examples

### Basic Bastion Host

```hcl
module "bastion" {
  source = "../../module/azure/bastion"

  bastion_name         = "bastion-main"
  resource_group_name  = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  virtual_network_name = azurerm_virtual_network.main.name
  subnet_cidr         = "10.0.1.0/26"
}
```

### Bastion with Existing Subnet

```hcl
module "bastion" {
  source = "../../module/azure/bastion"

  bastion_name        = "bastion-main"
  resource_group_name = azurerm_resource_group.main.name
  location           = azurerm_resource_group.main.location
  create_subnet      = false
  subnet_id         = azurerm_subnet.bastion.id
  sku               = "Premium"
  
  shareable_link_enabled = true
  tunneling_enabled      = true
  scale_units            = 4
}
```

### Premium SKU with All Features

```hcl
module "bastion" {
  source = "../../module/azure/bastion"

  bastion_name         = "bastion-premium"
  resource_group_name  = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  virtual_network_name = azurerm_virtual_network.main.name
  subnet_cidr         = "10.0.1.0/26"
  sku                 = "Premium"
  
  copy_paste_enabled     = true
  file_copy_enabled      = true
  shareable_link_enabled = true
  tunneling_enabled      = true
  scale_units            = 4
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- The Bastion subnet must be named exactly "AzureBastionSubnet" (this is an Azure requirement)
- The minimum subnet size is /26 (64 IP addresses)
- Basic SKU does not support scale units, file copy, shareable links, or tunneling
- Standard and Premium SKUs support scale units (2-50)
- Premium SKU features (shareable links, tunneling) require Premium SKU
- The module automatically creates a Standard SKU public IP address
- Lifecycle rules prevent accidental tag modifications
