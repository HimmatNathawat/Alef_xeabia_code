# Front Door WAF Policy Association
resource "azurerm_cdn_frontdoor_security_policy" "main" {
  name                     = var.security_policy_name
  cdn_frontdoor_profile_id = var.cdn_frontdoor_profile_id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = var.waf_policy_id

      dynamic "association" {
        for_each = var.associations
        content {
          dynamic "domain" {
            for_each = association.value.custom_domain_ids
            content {
              cdn_frontdoor_domain_id = domain.value
            }
          }
          patterns_to_match = association.value.patterns_to_match
        }
      }
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}
