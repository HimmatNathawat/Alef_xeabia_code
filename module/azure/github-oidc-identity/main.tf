locals {
  sanitized_names = {
    for s in var.github_subjects : s => (
      replace(
        replace(
          replace(
            replace(s, ":", "-"),   # replace :
            "/", "-"                # replace /
          ),
          "*", "wild"             # replace *
        ),
        " ", "-"                    # replace spaces
      )
    )
  }
}


resource "azuread_application" "this" {
  display_name = var.display_name
}

resource "azuread_service_principal" "this" {
  client_id = azuread_application.this.client_id
}


resource "azuread_application_password" "sp_secret" {
  count                 = var.create_az_ad_app_password  ? 1 : 0
  application_id        = azuread_application.this.id
  display_name          = var.display_name_for_app_pswd
  end_date              =  var.end_date_for_pswd_renewal  # 2 year
}

resource "azurerm_key_vault_secret" "sp_secret_in_kv" {
  count        =  var.create_az_ad_app_password  ? 1 : 0 
  name         = var.display_name_for_app_pswd
  value        = azuread_application_password.sp_secret[0].value
  key_vault_id = var.key_vault_id
}

resource "azuread_application_federated_identity_credential" "this" {
  for_each              = toset(var.github_subjects)
  application_id        = azuread_application.this.id
  display_name          = local.sanitized_names[each.value]
  issuer                = "https://token.actions.githubusercontent.com"
  subject               = each.value
  audiences             = ["api://AzureADTokenExchange"]
}

resource "azurerm_role_assignment" "this" {
  for_each = var.role_assignments

  scope              = each.value.scope
  principal_id       = azuread_service_principal.this.object_id
  role_definition_name = each.value.role_definition_name

  skip_service_principal_aad_check = true
}
