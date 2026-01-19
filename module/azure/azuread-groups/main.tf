# Azure AD Groups Module
# This module creates Azure AD groups and assigns them roles on specified resources

# Create Azure AD groups
resource "azuread_group" "groups" {
  for_each = var.groups

  display_name     = each.value.display_name
  description      = each.value.description
  security_enabled = each.value.security_enabled
  mail_enabled     = each.value.mail_enabled
  mail_nickname    = each.value.mail_nickname
}

# Assign roles to groups on specified resources
resource "azurerm_role_assignment" "group_role_assignments" {
  for_each = var.role_assignments

  scope                = each.value.scope
  role_definition_name = each.value.role_definition_name
  principal_id         = azuread_group.groups[each.value.group_key].object_id
}

# Add users to groups
resource "azuread_group_member" "group_members" {
  for_each = var.group_members

  group_object_id  = azuread_group.groups[each.value.group_key].object_id
  member_object_id = each.value.member_object_id
}
