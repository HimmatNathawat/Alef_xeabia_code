# Azure Container Registry Module
# Creates Azure Container Registry with specified configuration

# Container Registry
resource "azurerm_container_registry" "acr" {
  name                = var.registry_name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = var.sku
  admin_enabled       = var.admin_enabled
  tags                = merge(var.tags, { Created = formatdate("YYYY-MM-DD", timestamp()) })

  # Network access rules
  public_network_access_enabled = var.public_network_access_enabled

  # Encryption configuration removed - not supported in current Azure provider version

  # Identity configuration
  identity {
    type = var.identity_type
  }

  # Georeplications (only for Premium SKU)
  dynamic "georeplications" {
    for_each = var.sku == "Premium" ? var.georeplications : []
    content {
      location                  = georeplications.value.location
      zone_redundancy_enabled   = georeplications.value.zone_redundancy_enabled
      regional_endpoint_enabled = georeplications.value.regional_endpoint_enabled
    }
  }

  # Network rule set (only for Premium SKU) - COMMENTED OUT DUE TO SERVICE ENDPOINT ISSUE
  # dynamic "network_rule_set" {
  #   for_each = var.sku == "Premium" && var.network_rule_set != null ? [var.network_rule_set] : []
  #   content {
  #     default_action = network_rule_set.value.default_action
  #     
  #     dynamic "ip_rule" {
  #       for_each = network_rule_set.value.ip_rules
  #       content {
  #         action   = ip_rule.value.action
  #         ip_range = ip_rule.value.ip_range
  #       }
  #     }
  #     
  #     dynamic "virtual_network" {
  #       for_each = network_rule_set.value.virtual_networks
  #       content {
  #         action    = virtual_network.value.action
  #         subnet_id = virtual_network.value.subnet_id
  #       }
  #     }
  #   }
  # }

  # Retention and trust policies are separate resources - not supported within ACR resource

  # Scope maps and tokens are separate resources - not supported within ACR resource

  # Lifecycle
  lifecycle {
   prevent_destroy = true
   ignore_changes  = [tags["Created"]]
  }
}

# Private Endpoint removed - use module/azure/private-endpoint instead

# Key Vault Integration
# Grant ACR managed identity access to Key Vault (if enabled)
resource "azurerm_role_assignment" "acr_keyvault_secrets_user" {
  count                = var.enable_key_vault_integration && var.key_vault_id != "" ? 1 : 0
  scope                = var.key_vault_id
  role_definition_name = "Key Vault Secrets User"
  principal_id         = azurerm_container_registry.acr.identity[0].principal_id

  depends_on = [azurerm_container_registry.acr]
}
