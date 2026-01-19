variable "internal_lb_frontend_ip" {
  description = "Internal load balancer frontend IP address"
  type        = string
  default     = ""
}
variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "instance_count" {
  description = "Number of firewall instances"
  type        = number
  default     = 2
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "external_subnet_id" {
  description = "External subnet ID"
  type        = string
}

variable "internal_subnet_id" {
  description = "Internal subnet ID"
  type        = string
}

variable "ha_subnet_id" {
  description = "HA subnet ID"
  type        = string
}

variable "ha_management_subnet_id" {
  description = "HA Management subnet ID (mandatory for Azure Portal deployment)"
  type        = string
}



variable "enable_management_public_ips" {
  description = "Enable management public IPs for FortiGate instances"
  type        = bool
  default     = false
}

variable "enable_lb_public_ip" {
  description = "Enable public IP for Load Balancer (set to false for internal LB)"
  type        = bool
  default     = true
}

variable "external_private_ips" {
  description = "External private IP addresses"
  type        = list(string)
}

variable "internal_private_ips" {
  description = "Internal private IP addresses"
  type        = list(string)
}

variable "ha_private_ips" {
  description = "HA private IP addresses"
  type        = list(string)
}

variable "ha_management_private_ips" {
  description = "HA Management private IP addresses (optional, if not provided Dynamic allocation is used)"
  type        = list(string)
  default     = null
}

variable "vm_size" {
  description = "VM size for firewalls"
  type        = string
  default     = "Standard_F4s"  # Supports up to 4 NICs
}

variable "admin_username" {
  description = "Admin username"
  type        = string
  default     = "azureuser"
}

variable "admin_password" {
  description = "Admin password"
  type        = string
  sensitive   = true
}

variable "tags" {
  description = "Tags to apply"
  type        = map(string)
  default     = {}
}

# Azure Portal Specific Configuration
variable "vm_instance_architecture" {
  description = "VM instance architecture (X64 - Intel/AMD based processor)"
  type        = string
  default     = "X64"
  validation {
    condition = contains(["X64"], var.vm_instance_architecture)
    error_message = "VM instance architecture must be 'X64'."
  }
}

variable "vm_generation" {
  description = "VM generation (Gen1 for FortiGate 6.4-7.4)"
  type        = string
  default     = "Gen1"
  validation {
    condition = contains(["Gen1", "Gen2"], var.vm_generation)
    error_message = "VM generation must be 'Gen1' or 'Gen2'."
  }
}

variable "fortigate_name_prefix" {
  description = "FortiGate name prefix"
  type        = string
  default     = "fgt"
}

variable "image_sku" {
  description = "Image SKU - BYOL or FortiFlex"
  type        = string
  default     = "fortinet_fg-vm_byol"
  validation {
    condition = contains(["fortinet_fg-vm_byol", "fortinet_fg-vm", "fortinet_fg-vm_flex"], var.image_sku)
    error_message = "Image SKU must be 'fortinet_fg-vm_byol', 'fortinet_fg-vm', or 'fortinet_fg-vm_flex'."
  }
}

variable "image_version" {
  description = "Image version (e.g., 7.6.3)"
  type        = string
  default     = "7.6.3"
}

variable "size_2x_standard_f4s" {
  description = "Use 2x Standard F4s VMs"
  type        = bool
  default     = true
}

# Marketplace Configuration
variable "marketplace_offer" {
  description = "Fortinet marketplace offer to use"
  type        = string
  default     = "fortinet_fortigate-vm_v5"
  validation {
    condition = contains([
      "fortinet_fortigate-vm_v5",  # Fortinet FortiGate Next-Generation Firewall (VM)
      "fortinet_fortigate"         # Fortinet Next-Generation Firewall
    ], var.marketplace_offer)
    error_message = "Marketplace offer must be either 'fortinet_fortigate-vm_v5' or 'fortinet_fortigate'."
  }
}

variable "use_byol" {
  description = "Use BYOL licensing instead of pay-as-you-go"
  type        = bool
  default     = false
}

variable "custom_plan_name" {
  description = "Custom plan name (overrides default BYOL/PAYG selection)"
  type        = string
  default     = ""
}

variable "custom_plan_product" {
  description = "Custom plan product (overrides default marketplace offer)"
  type        = string
  default     = ""
}

variable "custom_plan_publisher" {
  description = "Custom plan publisher (overrides default 'fortinet')"
  type        = string
  default     = "fortinet"
}



# Availability Zones Configuration
variable "enable_availability_zones" {
  description = "Enable availability zones for high availability"
  type        = bool
  default     = true
}

variable "availability_zones" {
  description = "List of availability zones for the firewalls"
  type        = list(string)
  default     = ["1", "2"]
}

# Network Configuration

variable "accelerated_networking" {
  description = "Enable accelerated networking"
  type        = bool
  default     = true
}

variable "enable_external_public_ips" {
  description = "Enable public IPs for FortiGate external interfaces"
  type        = bool
  default     = false
}

# Load Balancer Configuration
variable "external_lb_public_ip" {
  description = "External load balancer public IP"
  type        = string
  default     = ""
}

variable "fortigate_a_management_public_ip" {
  description = "FortiGate A management public IP"
  type        = string
  default     = ""
}

variable "fortigate_b_management_public_ip" {
  description = "FortiGate B management public IP"
  type        = string
  default     = ""
}

# FortiManager Configuration
variable "connect_to_fortimanager" {
  description = "Connect to FortiManager"
  type        = bool
  default     = true
}

variable "forti_manager_ip" {
  description = "FortiManager IP address (optional)"
  type        = string
  default     = ""
}

variable "forti_manager_serial" {
  description = "FortiManager serial number (optional)"
  type        = string
  default     = ""
}

variable "serial_console" {
  description = "Enable serial console access"
  type        = bool
  default     = true
}

# FortiGate specific parameters
variable "forti_gate_session_sync" {
  description = "Enable FortiGate session synchronization"
  type        = bool
  default     = false
}

variable "forti_gate_probe_response" {
  description = "Enable FortiGate probe response"
  type        = bool
  default     = true
}

# Load Balancer Configuration
variable "lb_ports" {
  description = "List of ports to configure on the load balancer"
  type        = list(object({
    name        = string
    frontend_port = number
    backend_port  = number
    protocol      = string
  }))
  default = [
    {
      name         = "http"
      frontend_port = 80
      backend_port  = 80
      protocol      = "Tcp"
    },
    {
      name         = "https"
      frontend_port = 443
      backend_port  = 443
      protocol      = "Tcp"
    },
    {
      name         = "ssh"
      frontend_port = 22
      backend_port  = 22
      protocol      = "Tcp"
    }
  ]
}

variable "lb_health_probe_port" {
  description = "Port for load balancer health probe"
  type        = number
  default     = 80
}

variable "lb_health_probe_protocol" {
  description = "Protocol for load balancer health probe"
  type        = string
  default     = "Tcp"
}

variable "lb_health_probe_interval" {
  description = "Interval in seconds for load balancer health probe"
  type        = number
  default     = 15
}

variable "lb_health_probe_timeout" {
  description = "Timeout in seconds for load balancer health probe"
  type        = number
  default     = 5
}

variable "lb_health_probe_unhealthy_threshold" {
  description = "Number of failed probes before marking unhealthy"
  type        = number
  default     = 2
}

variable "create_internal_generic_rule" {
  description = "Create a generic internal LB rule with protocol 'All' (catch-all rule)"
  type        = bool
  default     = false
}

# High Availability Configuration
variable "ha_mode" {
  description = "High Availability mode: 'active-active' or 'active-passive'"
  type        = string
  default     = "active-passive"
}

variable "primary_firewall_index" {
  description = "Index of the primary firewall (0 or 1) for active-passive mode"
  type        = number
  default     = 0
}

# VM Diagnostics Configuration
variable "enable_boot_diagnostics" {
  description = "Enable boot diagnostics for the VMs"
  type        = bool
  default     = true
}

variable "boot_diagnostics_storage_account" {
  description = "Storage account for boot diagnostics (empty for managed storage)"
  type        = string
  default     = ""
}

variable "enable_system_assigned_identity" {
  description = "Enable system assigned managed identity for the VMs"
  type        = bool
  default     = true
}

# Key Vault Integration
variable "key_vault_id" {
  description = "ID of the Key Vault for storing secrets and certificates"
  type        = string
  default     = ""
}

variable "key_vault_name" {
  description = "Name of the Key Vault for storing secrets and certificates"
  type        = string
  default     = ""
}

# Load Balancer Alert Configuration
variable "enable_lb_alerts" {
  description = "Enable load balancer alerts"
  type        = bool
  default     = false
}

variable "lb_alert_action_group_id" {
  description = "Action group ID for load balancer alerts"
  type        = string
  default     = ""
}

variable "lb_alert_target" {
  description = "Which load balancer to monitor: 'external' or 'internal'"
  type        = string
  default     = "internal"
  validation {
    condition     = contains(["external", "internal"], var.lb_alert_target)
    error_message = "lb_alert_target must be either 'external' or 'internal'."
  }
}

variable "lb_health_probe_failed_threshold" {
  description = "Threshold for health probe failed alert (percentage)"
  type        = number
  default     = 50
}

variable "lb_data_path_availability_threshold" {
  description = "Threshold for data path availability alert (percentage)"
  type        = number
  default     = 99
}

variable "lb_snat_port_exhaustion_threshold" {
  description = "Threshold for SNAT port exhaustion alert (percentage)"
  type        = number
  default     = 90
}

variable "lb_snat_ports_high_threshold" {
  description = "Threshold for SNAT ports high alert (percentage)"
  type        = number
  default     = 80
}
