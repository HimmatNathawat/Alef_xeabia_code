# Resource Group
variable "resource_group_name" {
  description = "The name of the resource group in which to create Service Bus resources"
  type        = string
}

# Location
variable "location" {
  description = "The Azure region where resources will be created"
  type        = string
}

# Service Bus Namespace
variable "servicebus_namespace_name" {
  description = "The name of the Service Bus Namespace"
  type        = string
}

# SKU for Namespace
variable "sku" {
  description = "The SKU for the Service Bus Namespace"
  type        = string
}

# Queue
variable "queue_name" {
  description = "The name of the Service Bus Queue"
  type        = string
}

# Topic
variable "topic_name" {
  description = "The name of the Service Bus Topic"
  type        = string
}

# Subscription
variable "subscription_name" {
  description = "The name of the Service Bus Subscription"
  type        = string
}

# Tags
variable "tags" {
  description = "A map of tags to assign to the resources"
  type        = map(string)
  default     = {}
}
variable "capacity" {
  description = "The capacity (Messaging Units) for Premium SKU. Allowed: 1, 2, 4, 8, 16"
  type        = number
  
}
variable "premium_partitions" {
  description = "Number of partitions for Premium SKU. Allowed values: 1, 2, or 4."
  type        = number
  
}

