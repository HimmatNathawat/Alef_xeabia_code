# Outputs for Azure AD Groups Module

output "groups" {
  description = "Map of created Azure AD groups"
  value = {
    for key, group in azuread_group.groups : key => {
      object_id    = group.object_id
      display_name = group.display_name
      description  = group.description
    }
  }
}

output "group_object_ids" {
  description = "Map of group keys to their object IDs"
  value = {
    for key, group in azuread_group.groups : key => group.object_id
  }
}

output "role_assignments" {
  description = "Map of created role assignments"
  value = {
    for key, assignment in azurerm_role_assignment.group_role_assignments : key => {
      id                   = assignment.id
      scope                = assignment.scope
      role_definition_name = assignment.role_definition_name
      principal_id         = assignment.principal_id
    }
  }
}
