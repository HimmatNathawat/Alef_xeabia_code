variable "name" {
  description = "Name of the Data Collection Rule"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "workspace_resource_id" {
  description = "Resource ID of Log Analytics Workspace"
  type        = string
}

variable "target_resource_id" {
  description = "Target resource ID for association (RG, VM, etc.)"
  type        = string
}

variable "association_name" {
  description = "Name of the association"
  type        = string
  default     = "dcr-association"
}

variable "create_association" {
  description = "Whether to create association in this module"
  type        = bool
  default     = true
}

variable "include_windows_event" {
  description = "Include Windows Event logs configuration"
  type        = bool
  default     = true
}

variable "include_syslog" {
  description = "Include Syslog configuration"
  type        = bool
  default     = true
}

variable "destination_name" {
  description = "Name for Log Analytics destination"
  type        = string
  default     = "law-dst"
}

variable "perf_counter_name" {
  description = "Performance counter data source name"
  type        = string
  default     = "perf-default"
}

variable "perf_sampling_frequency_in_seconds" {
  description = "Perf sampling frequency"
  type        = number
  default     = 60
}

variable "perf_counter_specifiers" {
  description = "List of perf counter specifiers"
  type        = list(string)
  default     = [
    "\\\\Processor(_Total)\\\\% Processor Time",
    "\\\\Memory\\\\Available MBytes",
    "\\\\LogicalDisk(_Total)\\\\% Free Space"
  ]
}

variable "syslog_name" {
  description = "Syslog data source name"
  type        = string
  default     = "linux-syslog"
}

variable "syslog_facility_names" {
  description = "Syslog facility names"
  type        = list(string)
  default     = ["auth", "authpriv", "kern", "daemon", "syslog", "user", "local0", "local1", "local2", "local3", "local4", "local5", "local6", "local7"]
}

variable "syslog_log_levels" {
  description = "Syslog log levels"
  type        = list(string)
  default     = ["Debug", "Info", "Notice", "Warning", "Error", "Critical", "Alert", "Emergency"]
}

variable "streams" {
  description = "List of streams to route in data_flow"
  type        = list(string)
  default     = ["Microsoft-Perf", "Microsoft-Syslog"]
}

variable "tags" {
  description = "Tags to apply to the DCR"
  type        = map(string)
  default     = {}
}

