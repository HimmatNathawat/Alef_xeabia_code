locals {
  tags = {
    Purpose     = "Alert-metrics"
    Owner       = "Alef"
    Build       = "IAC"
    Environment = "Global"
    Data        = "PII"
    CrownJewel  = "No"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

data "azurerm_resource_group" "global_shared" {
  name = "global-shared"
}

data "azurerm_log_analytics_workspace" "law_global" {
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

module "global_dcr_uaenorth" {
  source                = "../../../../module/azure/monitor-dcr"
  name                  = "global-dcr"
  location              = "uaenorth"
  resource_group_name   = data.azurerm_resource_group.global_shared.name
  workspace_resource_id = data.azurerm_log_analytics_workspace.law_global.id
  target_resource_id    = data.azurerm_resource_group.global_shared.id
  association_name      = "global-dcr-assoc"
  create_association    = false
  include_windows_event = false
  include_syslog        = true
  destination_name      = "la-475203748"
  streams               = ["Microsoft-Perf", "Microsoft-Syslog"]
  perf_counter_name     = "perfCounterDataSource60"
  perf_sampling_frequency_in_seconds = 60
  perf_counter_specifiers = [
    "\\Processor Information(_Total)\\% Processor Time",
    "\\Processor Information(_Total)\\% Privileged Time",
    "\\Processor Information(_Total)\\% User Time",
    "\\Processor Information(_Total)\\Processor Frequency",
    "\\System\\Processes",
    "\\Process(_Total)\\Thread Count",
    "\\Process(_Total)\\Handle Count",
    "\\System\\System Up Time",
    "\\System\\Context Switches/sec",
    "\\System\\Processor Queue Length",
    "\\Memory\\% Committed Bytes In Use",
    "\\Memory\\Available Bytes",
    "\\Memory\\Committed Bytes",
    "\\Memory\\Cache Bytes",
    "\\Memory\\Pool Paged Bytes",
    "\\Memory\\Pool Nonpaged Bytes",
    "\\Memory\\Pages/sec",
    "\\Memory\\Page Faults/sec",
    "\\Process(_Total)\\Working Set",
    "\\Process(_Total)\\Working Set - Private",
    "\\LogicalDisk(_Total)\\% Disk Time",
    "\\LogicalDisk(_Total)\\% Disk Read Time",
    "\\LogicalDisk(_Total)\\% Disk Write Time",
    "\\LogicalDisk(_Total)\\% Idle Time",
    "\\LogicalDisk(_Total)\\Disk Bytes/sec",
    "\\LogicalDisk(_Total)\\Disk Read Bytes/sec",
    "\\LogicalDisk(_Total)\\Disk Write Bytes/sec",
    "\\LogicalDisk(_Total)\\Disk Transfers/sec",
    "\\LogicalDisk(_Total)\\Disk Reads/sec",
    "\\LogicalDisk(_Total)\\Disk Writes/sec",
    "\\LogicalDisk(_Total)\\Avg. Disk sec/Transfer",
    "\\LogicalDisk(_Total)\\Avg. Disk sec/Read",
    "\\LogicalDisk(_Total)\\Avg. Disk sec/Write",
    "\\LogicalDisk(_Total)\\Avg. Disk Queue Length",
    "\\LogicalDisk(_Total)\\Avg. Disk Read Queue Length",
    "\\LogicalDisk(_Total)\\Avg. Disk Write Queue Length",
    "\\LogicalDisk(_Total)\\% Free Space",
    "\\LogicalDisk(_Total)\\Free Megabytes",
    "\\Network Interface(*)\\Bytes Total/sec",
    "\\Network Interface(*)\\Bytes Sent/sec",
    "\\Network Interface(*)\\Bytes Received/sec",
    "\\Network Interface(*)\\Packets/sec",
    "\\Network Interface(*)\\Packets Sent/sec",
    "\\Network Interface(*)\\Packets Received/sec",
    "\\Network Interface(*)\\Packets Outbound Errors",
    "\\Network Interface(*)\\Packets Received Errors",
    "Processor(*)\\% Processor Time",
    "Processor(*)\\% Idle Time",
    "Processor(*)\\% User Time",
    "Processor(*)\\% Nice Time",
    "Processor(*)\\% Privileged Time",
    "Processor(*)\\% IO Wait Time",
    "Processor(*)\\% Interrupt Time",
    "Memory(*)\\Available MBytes Memory",
    "Memory(*)\\% Available Memory",
    "Memory(*)\\Used Memory MBytes",
    "Memory(*)\\% Used Memory",
    "Memory(*)\\Pages/sec",
    "Memory(*)\\Page Reads/sec",
    "Memory(*)\\Page Writes/sec",
    "Memory(*)\\Available MBytes Swap",
    "Memory(*)\\% Available Swap Space",
    "Memory(*)\\Used MBytes Swap Space",
    "Memory(*)\\% Used Swap Space",
    "Process(*)\\Pct User Time",
    "Process(*)\\Pct Privileged Time",
    "Process(*)\\Used Memory",
    "Process(*)\\Virtual Shared Memory",
    "Logical Disk(*)\\% Free Inodes",
    "Logical Disk(*)\\% Used Inodes",
    "Logical Disk(*)\\Free Megabytes",
    "Logical Disk(*)\\% Free Space",
    "Logical Disk(*)\\% Used Space",
    "Logical Disk(*)\\Logical Disk Bytes/sec",
    "Logical Disk(*)\\Disk Read Bytes/sec",
    "Logical Disk(*)\\Disk Write Bytes/sec",
    "Logical Disk(*)\\Disk Transfers/sec",
    "Logical Disk(*)\\Disk Reads/sec",
    "Logical Disk(*)\\Disk Writes/sec",
    "Network(*)\\Total Bytes Transmitted",
    "Network(*)\\Total Bytes Received",
    "Network(*)\\Total Bytes",
    "Network(*)\\Total Packets Transmitted",
    "Network(*)\\Total Packets Received",
    "Network(*)\\Total Rx Errors",
    "Network(*)\\Total Tx Errors",
    "Network(*)\\Total Collisions",
    "System(*)\\Uptime",
    "System(*)\\Load1",
    "System(*)\\Load5",
    "System(*)\\Load15",
    "System(*)\\Users",
    "System(*)\\Unique Users",
    "System(*)\\CPUs"
  ]
  syslog_name           = "sysLogsDataSource-1688419672"
  syslog_facility_names = [
    "alert","audit","auth","authpriv","clock","cron","daemon","ftp","kern","local0","local1","local2","local3","local4","local5","local6","local7","lpr","mail","news","nopri","ntp","syslog","user","uucp"
  ]
  syslog_log_levels     = ["Debug","Info","Notice","Warning","Error","Critical","Alert","Emergency"]
  tags = {
    Purpose     = "Alert-metrics"
    Owner       = "Alef"
    Build       = "IAC"
    Environment = "Global"
    Data        = "PII"
    CrownJewel  = "No"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }
}

