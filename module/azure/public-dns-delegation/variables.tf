variable "parent_zone_name" {
  description = "Parent DNS zone name where NS record will be created"
  type        = string
}

variable "parent_resource_group_name" {
  description = "Resource group name of the parent DNS zone"
  type        = string
}

variable "record_name" {
  description = "NS record name (typically child zone label, e.g., 'nprd')"
  type        = string
}

variable "name_servers" {
  description = "List of name server FQDNs for the child zone"
  type        = list(string)
}

variable "ttl" {
  description = "TTL for the NS record"
  type        = number
  default     = 3600
}

variable "tags" {
  description = "Tags to apply to the NS record"
  type        = map(string)
  default     = {}
}
