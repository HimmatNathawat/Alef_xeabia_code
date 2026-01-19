#########################################################
# Variables for Logic App Consumption Module
#########################################################

# Logic App Name
variable "logicapp_name" {
  description = "Name of the Logic App"
  type        = string
}

# Azure Location (Region)
variable "location" {
  description = "Azure location where the Logic App will be deployed"
  type        = string
}

# Resource Group Name
variable "resource_group_name" {
  description = "Name of the resource group where the Logic App will be created"
  type        = string
}

# Slack Incoming Webhook URL
variable "slack_webhook_url" {
  description = "Slack Incoming Webhook URL for sending messages"
  type        = string
  sensitive   = true
}

# Log Analytics Workspace ID for Diagnostics
variable "log_analytics_workspace_id" {
  description = "Resource ID of the Log Analytics Workspace for storing Logic App diagnostics"
  type        = string
}

# Tags for Logic App
variable "tags" {
  description = "Tags to assign to the Logic App resource"
  type        = map(string)
  default     = {}
}
