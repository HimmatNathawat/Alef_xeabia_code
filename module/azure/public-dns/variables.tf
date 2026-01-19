variable "enable_soa_records" {
  description = "Enable custom SOA records for DNS zones (disabled by default, can be enabled later)"
  type        = bool
  default     = false
}

variable "soa_email" {
  description = "Email address for SOA record (used when enable_soa_records is true)"
  type        = string
  default     = "admin@example.com"
}

variable "dns_zone_name" {
  description = "The name of the DNS zone. Must be a valid domain name."
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group in which to create the DNS zone"
  type        = string
}

variable "tags" {
  description = "A mapping of tags to assign to the resource"
  type        = map(string)
  default     = {}
}

variable "a_records" {
  description = "Map of A records to create"
  type = map(object({
    ttl     = number
    records = optional(list(string))
  }))
  default = {}
}

variable "aaaa_records" {
  description = "Map of AAAA (IPv6) records to create"
  type = map(object({
    ttl     = number
    records = optional(list(string))
  }))
  default = {}
}

variable "caa_records" {
  description = "Map of CAA records to create"
  type = map(object({
    ttl = number
    records = list(object({
      flags = number
      tag   = string
      value = string
    }))
  }))
  default = {}
}

variable "cname_records" {
  description = "Map of CNAME records to create"
  type = map(object({
    ttl    = number
    record = optional(string)
  }))
  default = {}
}

variable "mx_records" {
  description = "Map of MX records to create"
  type = map(object({
    ttl = number
    records = list(object({
      preference = number
      exchange   = string
    }))
  }))
  default = {}
}

variable "ns_records" {
  description = "Map of NS records to create"
  type = map(object({
    ttl     = number
    records = list(string)
  }))
  default = {}
}

variable "ptr_records" {
  description = "Map of PTR records to create"
  type = map(object({
    ttl     = number
    records = list(string)
  }))
  default = {}
}

variable "srv_records" {
  description = "Map of SRV records to create"
  type = map(object({
    ttl = number
    records = list(object({
      priority = number
      weight   = number
      port     = number
      target   = string
    }))
  }))
  default = {}
}

variable "txt_records" {
  description = "Map of TXT records to create"
  type = map(object({
    ttl     = number
    records = list(string)
  }))
  default = {}
}
