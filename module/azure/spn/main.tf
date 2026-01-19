resource "azuread_application" "app" {
  display_name            = var.name
  prevent_duplicate_names = true

  lifecycle {
    ignore_changes = [
      # Prevent Terraform from modifying permissions, roles, MS Graph defaults
      required_resource_access,
      api,
      web,
      public_client,
      optional_claims,

      # Prevent touching branding / UI-related values
      logo_url,
      tags,
      owners,

      # Ignore automatically added configuration by Azure
      group_membership_claims,
    ]
  }
}

resource "azuread_service_principal" "sp" {
  client_id = azuread_application.app.client_id

  lifecycle {
    ignore_changes = [
      # IMPORTANT: This prevents deletion of federated credentials (OIDC)
      features,
      feature_tags,

      # Do NOT touch permissions or claims – avoid accidental resets
      app_roles,
      app_role_ids,
      oauth2_permission_scope_ids,
      oauth2_permission_scopes,

      # Do NOT modify SSO configuration
      homepage_url,
      logout_url,
      redirect_uris,
      login_url,
      preferred_single_sign_on_mode,

      # Do NOT modify platform-created settings
      tags,
      owners,
      service_principal_names,
    ]
  }
}

resource "azuread_application_password" "secret" {
  count          = var.create_secret ? 1 : 0
  application_id = azuread_application.app.id
  display_name   = "${var.name}-terraform-secret"
}
