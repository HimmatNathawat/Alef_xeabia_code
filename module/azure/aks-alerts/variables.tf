# AKS Alerts Module Variables

variable "aks_cluster_id" {
  description = "The ID of the AKS cluster"
  type        = string
}

variable "aks_cluster_name" {
  description = "The name of the AKS cluster"
  type        = string
}

variable "aks_node_resource_group" {
  description = "The node resource group name for the AKS cluster"
  type        = string
}

variable "resource_group_name" {
  description = "The resource group name where alerts will be created"
  type        = string
}

variable "enable_alerts" {
  description = "Enable monitoring alerts for AKS"
  type        = bool
  default     = true
}

variable "action_group_id" {
  description = "Action group ID for alert notifications"
  type        = string
  default     = ""
}

variable "lb_ids" {
  description = "List of Load Balancer IDs for alerts (from data source)"
  type        = list(string)
  default     = []
}

variable "lb_names" {
  description = "List of Load Balancer names for alerts (from data source)"
  type        = list(string)
  default     = []
}

variable "vmss_ids" {
  description = "List of VMSS IDs for alerts (from data source)"
  type        = list(string)
  default     = []
}

variable "vmss_names" {
  description = "List of VMSS names for alerts (from data source)"
  type        = list(string)
  default     = []
}
variable "lb_id" {
  description = "Load balancer ID for alerts (optional, will use data source if not provided)"
  type        = string
  default     = ""
}

variable "lb_name" {
  description = "Load balancer name for alerts (optional, will use data source if not provided)"
  type        = string
  default     = ""
}

variable "vmss_id" {
  description = "VMSS ID for alerts (optional, will use data source if not provided)"
  type        = string
  default     = ""
}

variable "vmss_name" {
  description = "VMSS name for alerts (optional, will use data source if not provided)"
  type        = string
  default     = ""
}

variable "alerts" {
  description = "Configuration for AKS alerts"
  type = object({
    api_server_down = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    cluster_unhealthy = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    node_cpu_pressure = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    node_memory_pressure = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    node_disk_pressure = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    node_not_ready = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    lb_health_probe_failed = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    lb_data_path_availability = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    lb_snat_port_exhaustion = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    lb_snat_ports_high = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    vmss_cpu_critical = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
    vmss_memory_critical = optional(object({
      enabled     = bool
      threshold   = number
      severity    = number
      frequency   = optional(string)
      window_size = optional(string)
    }))
  })
  default = {}
}

variable "tags" {
  description = "Tags to apply to alert resources"
  type        = map(string)
  default     = {}
}

