# Variables for Azure AD Groups Module

variable "groups" {
  description = "Map of Azure AD groups to create"
  type = map(object({
    display_name     = string
    description      = string
    security_enabled = bool
    mail_enabled     = bool
    mail_nickname    = string
  }))
  default = {}
}

variable "role_assignments" {
  description = "Map of role assignments for groups"
  type = map(object({
    scope                = string
    role_definition_name = string
    group_key            = string
  }))
  default = {}
}

variable "group_members" {
  description = "Map of users to add to groups"
  type = map(object({
    group_key        = string
    member_object_id = string
  }))
  default = {}
}
