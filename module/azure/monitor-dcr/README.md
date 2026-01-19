# Monitor Data Collection Rule (DCR) Module

This Terraform module creates Azure Monitor Data Collection Rules (DCR) for collecting performance counters, Windows Event logs, and Syslog data from virtual machines and other resources. DCRs are used with Azure Monitor Agent to collect telemetry data.

## Features

- **Performance Counters**: Collect Windows and Linux performance metrics
- **Windows Event Logs**: Collect Windows Event Log data
- **Syslog**: Collect Linux Syslog data
- **Log Analytics Integration**: Route data to Log Analytics Workspace
- **Flexible Configuration**: Configurable counter specifiers, log levels, and facilities
- **Association Support**: Optional automatic association with target resources
- **Multiple Streams**: Support for multiple data streams (Perf, Syslog, WindowsEvent)

## Usage

```hcl
module "monitor_dcr" {
  source = "../../module/azure/monitor-dcr"

  name                = "dcr-vm-monitoring"
  location            = "East US"
  resource_group_name = "rg-monitoring"
  workspace_resource_id = "/subscriptions/.../workspaces/law-prod"
  target_resource_id  = "/subscriptions/.../resourceGroups/rg-vms"

  # Performance Counters
  perf_counter_specifiers = [
    "\\Processor(_Total)\\% Processor Time",
    "\\Memory\\Available MBytes",
    "\\LogicalDisk(_Total)\\% Free Space",
    "\\Network Interface(*)\\Bytes Total/sec"
  ]
  perf_sampling_frequency_in_seconds = 60

  # Windows Event Logs
  include_windows_event = true

  # Syslog
  include_syslog = true
  syslog_facility_names = ["auth", "authpriv", "kern", "daemon"]
  syslog_log_levels     = ["Warning", "Error", "Critical"]

  # Streams
  streams = ["Microsoft-Perf", "Microsoft-Syslog", "Microsoft-WindowsEvent"]

  # Association
  create_association = true
  association_name   = "dcr-vm-association"

  tags = {
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}
```

## Input Variables

| Name | Description | Type | Required | Default |
|------|-------------|------|:--------:|---------|
| name | Name of the Data Collection Rule | string | yes | - |
| location | Azure region | string | yes | - |
| resource_group_name | Resource group name | string | yes | - |
| workspace_resource_id | Resource ID of Log Analytics Workspace | string | yes | - |
| target_resource_id | Target resource ID for association (RG, VM, etc.) | string | yes | - |
| association_name | Name of the association | string | no | "dcr-association" |
| create_association | Whether to create association in this module | bool | no | true |
| include_windows_event | Include Windows Event logs configuration | bool | no | true |
| include_syslog | Include Syslog configuration | bool | no | true |
| destination_name | Name for Log Analytics destination | string | no | "law-dst" |
| perf_counter_name | Performance counter data source name | string | no | "perf-default" |
| perf_sampling_frequency_in_seconds | Perf sampling frequency | number | no | 60 |
| perf_counter_specifiers | List of perf counter specifiers | list(string) | no | See below |
| syslog_name | Syslog data source name | string | no | "linux-syslog" |
| syslog_facility_names | Syslog facility names | list(string) | no | See below |
| syslog_log_levels | Syslog log levels | list(string) | no | See below |
| streams | List of streams to route in data_flow | list(string) | no | ["Microsoft-Perf", "Microsoft-Syslog"] |
| tags | Tags to apply to the DCR | map(string) | no | {} |

### Default Values

**perf_counter_specifiers:**
- `\\Processor(_Total)\\% Processor Time`
- `\\Memory\\Available MBytes`
- `\\LogicalDisk(_Total)\\% Free Space`

**syslog_facility_names:**
- `["auth", "authpriv", "kern", "daemon", "syslog", "user", "local0", "local1", "local2", "local3", "local4", "local5", "local6", "local7"]`

**syslog_log_levels:**
- `["Debug", "Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]`

## Outputs

| Name | Description |
|------|-------------|
| data_collection_rule_id | ID of the created Data Collection Rule |
| association_id | ID of the DCR association |

## Examples

### Windows VM Monitoring

```hcl
module "monitor_dcr" {
  source = "../../module/azure/monitor-dcr"

  name                = "dcr-windows-vms"
  location            = "East US"
  resource_group_name = "rg-monitoring"
  workspace_resource_id = azurerm_log_analytics_workspace.main.id
  target_resource_id  = azurerm_resource_group.vms.id

  include_windows_event = true
  include_syslog       = false

  perf_counter_specifiers = [
    "\\Processor(_Total)\\% Processor Time",
    "\\Memory\\Available MBytes",
    "\\LogicalDisk(C:)\\% Free Space"
  ]

  streams = ["Microsoft-Perf", "Microsoft-WindowsEvent"]
}
```

### Linux VM Monitoring

```hcl
module "monitor_dcr" {
  source = "../../module/azure/monitor-dcr"

  name                = "dcr-linux-vms"
  location            = "East US"
  resource_group_name = "rg-monitoring"
  workspace_resource_id = azurerm_log_analytics_workspace.main.id
  target_resource_id  = azurerm_resource_group.vms.id

  include_windows_event = false
  include_syslog       = true

  syslog_facility_names = ["auth", "authpriv", "kern", "daemon", "syslog"]
  syslog_log_levels     = ["Warning", "Error", "Critical", "Alert", "Emergency"]

  perf_counter_specifiers = [
    "\\Processor(_Total)\\% Processor Time",
    "\\Memory\\Available MBytes"
  ]

  streams = ["Microsoft-Perf", "Microsoft-Syslog"]
}
```

### Comprehensive Monitoring

```hcl
module "monitor_dcr" {
  source = "../../module/azure/monitor-dcr"

  name                = "dcr-comprehensive"
  location            = "East US"
  resource_group_name = "rg-monitoring"
  workspace_resource_id = azurerm_log_analytics_workspace.main.id
  target_resource_id  = azurerm_virtual_machine.main.id

  perf_sampling_frequency_in_seconds = 30

  perf_counter_specifiers = [
    "\\Processor(_Total)\\% Processor Time",
    "\\Memory\\Available MBytes",
    "\\LogicalDisk(_Total)\\% Free Space",
    "\\Network Interface(*)\\Bytes Total/sec",
    "\\Network Interface(*)\\Packets/sec"
  ]

  include_windows_event = true
  include_syslog       = true

  streams = ["Microsoft-Perf", "Microsoft-Syslog", "Microsoft-WindowsEvent"]

  create_association = true
}
```

### Without Association

```hcl
module "monitor_dcr" {
  source = "../../module/azure/monitor-dcr"

  name                = "dcr-no-association"
  location            = "East US"
  resource_group_name = "rg-monitoring"
  workspace_resource_id = azurerm_log_analytics_workspace.main.id
  target_resource_id  = azurerm_resource_group.vms.id

  create_association = false

  perf_counter_specifiers = [
    "\\Processor(_Total)\\% Processor Time"
  ]
}
```

## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.5.0 |
| azurerm | >= 3.0 |

## Notes

- DCRs are used with Azure Monitor Agent (AMA) to collect telemetry
- Performance counter specifiers use Windows format (backslashes)
- Windows Event Logs collect Application and System logs at levels 1-3 (Critical, Error, Warning)
- Syslog facilities and log levels can be customized based on requirements
- Associations link DCRs to target resources (resource groups, VMs, etc.)
- Multiple streams can be configured to route different data types
- Sampling frequency affects data collection rate and costs
- The module supports both Windows and Linux monitoring scenarios
