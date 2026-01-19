# Azure Event Hub Module

This Terraform module creates an Azure Event Hub namespace with an event hub, consumer groups, and managed identity support.

## Features

- **High Throughput**: Partitioning support for scalable message processing
- **Consumer Groups**: Parallel processing with multiple consumer groups
- **Managed Identity**: Secure authentication without storing credentials
- **Private Connectivity**: Support for private endpoints and secure networking
- **Pay-as-you-go**: Standard tier with flexible pricing
- **Message Retention**: Configurable message retention settings

## Usage

```hcl
module "event_hub" {
  source = "../../module/azure/eventhub"

  # Basic Configuration
  namespace_name     = "eh-namespace-example"
  resource_group_name = "rg-example"
  location          = "East US"

  # Event Hub Configuration
  eventhub_name = "eventhub-example"
  partition_count = 4
  message_retention = 7

  # Consumer Groups
  consumer_group_name = "consumer-group-1"

  # Network Configuration
  public_network_access_enabled = false

  # Managed Identity
  identity_type = "SystemAssigned"

  tags = {
    Environment = "Production"
    Purpose     = "Event Streaming"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required |
|------|-------------|------|:--------:|
| namespace_name | Name of the Event Hub namespace | string | yes |
| resource_group_name | Resource group name | string | yes |
| location | Azure region | string | yes |
| eventhub_name | Name of the event hub | string | yes |
| consumer_group_name | Name of the consumer group | string | yes |
| partition_count | Number of partitions for the event hub | number | no |
| message_retention | Message retention in days | number | no |
| public_network_access_enabled | Enable public network access | bool | no |
| identity_type | Identity type (SystemAssigned, UserAssigned) | string | no |
| tags | Tags to apply | map(string) | no |

## Outputs

| Name | Description |
|------|-------------|
| eventhub_namespace_id | ID of the namespace |
| eventhub_namespace_name | Name of the namespace |
| eventhub_id | ID of the event hub |
| consumer_group_id | ID of the consumer group |
| connection_strings | Connection strings (sensitive) |

## Examples

### Basic Event Hub

```hcl
module "basic_event_hub" {
  source = "../../module/azure/eventhub"

  namespace_name     = "eh-basic"
  resource_group_name = "rg-example"
  location          = "East US"
  eventhub_name     = "eventhub-basic"
  consumer_group_name = "default"
}
```

### High Throughput Event Hub

```hcl
module "high_throughput_event_hub" {
  source = "../../module/azure/eventhub"

  namespace_name     = "eh-high-throughput"
  resource_group_name = "rg-example"
  location          = "East US"
  eventhub_name     = "eventhub-high-throughput"
  partition_count   = 32
  message_retention = 7
  consumer_group_name = "processing-group"
}
```

### Private Event Hub

```hcl
module "private_event_hub" {
  source = "../../module/azure/eventhub"

  namespace_name     = "eh-private"
  resource_group_name = "rg-example"
  location          = "East US"
  eventhub_name     = "eventhub-private"
  consumer_group_name = "private-group"

  public_network_access_enabled = false
  identity_type = "SystemAssigned"
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.0 |
| azurerm | >= 3.0 |

## Notes

- Event Hub namespaces use Standard tier with pay-as-you-go pricing
- Partition count determines the maximum throughput capacity
- Consumer groups enable parallel processing of messages
- Managed identity provides secure authentication without credentials
- Private connectivity options support enterprise security requirements
