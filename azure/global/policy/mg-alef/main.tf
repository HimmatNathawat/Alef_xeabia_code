# Consolidated Policy Configuration for mg-alef (rgms_alefeducation)
# This file consolidates all policy module calls for management group rgms_alefeducation

# Data source for management group
data "azurerm_management_group" "alef" {
  name = "rgms_alefeducation"
}

# 1. Activity Log Retention Assignment Policy
module "activity_log_retention_assignment" {
  source = "../../../../module/azure/policy/activity-log-retention-assignment"
  
  policy_assignment_name = "Activity-Log-Retention"
  management_group_id    = data.azurerm_management_group.alef.id
  display_name           = "Activity log should be retained for at least one year"
  description            = "Ensures Activity logs are retained for at least 365 days for compliance."
  enforce                = true
}

# 2. Allowed Locations Policy (UAE North only at root level)
module "allowed_locations" {
  source = "../../../../module/azure/policy/allowed-locations"
  
  management_group_id = data.azurerm_management_group.alef.id
  assignment_name     = "Allowed-Locations"
  display_name        = "Allowed locations for resources"
  description         = "Restricts resource deployment to UAE North region only at root tenant level"
  allowed_locations   = ["UAE North"]
}

# 3. Audit Resource RG Location Matches Policy
module "audit_resource_rg_location_matches" {
  source = "../../../../module/azure/policy/audit-resource-rg-location-matches"
  
  policy_assignment_name = "Audit-RG-Location"
  management_group_id    = data.azurerm_management_group.alef.id
  location               = ["UAE North"]
  display_name           = "Audit resource location matches resource group location"
  description            = "Audits that resources are deployed in the same location as their resource group"
  enforce                = false
}

# 4. Azure DDoS Protection Policy
module "azure_ddos_protection" {
  source = "../../../../module/azure/policy/azure-ddos-protection"
  
  management_group_id    = data.azurerm_management_group.alef.id
  description            = "Audits whether Azure DDoS Protection is enabled for virtual networks"
  enforce                = true
  assignment_name        = "ddos-protection-audit"
  display_name           = "Audit: Azure DDoS Protection should be enabled"
}

# 5. Azure Key Vault Managed Policy
module "azure_key_vault_managed" {
  source = "../../../../module/azure/policy/azure-key-vault-managed"
  
  management_group_id    = data.azurerm_management_group.alef.id
  description            = "Audits whether Azure Key Vault is using managed HSM"
  enforce                = true
  assignment_name        = "keyvault-managed-hsm"
  display_name           = "Audit: Azure Key Vault should use managed HSM"
}

# 6. Boot Diagnostics Policy
module "boot_diagnostics" {
  source = "../../../../module/azure/policy/boot-diagnostics"
  
  management_group_id        = data.azurerm_management_group.alef.id
  policy_definition_name     = "bootdiag-audit-policy"
  policy_type                = "Custom"
  mode                       = "Indexed"
  policy_display_name        = "Audit VMs without Boot Diagnostics"
  description                = "Audits whether boot diagnostics are enabled on virtual machines in this management group"
  assignment_name            = "bootdiag-audit"
  assignment_display_name    = "Audit Boot Diagnostics should be enabled on all VMs"
  assignment_description     = "Audits whether boot diagnostics are enabled on virtual machines in this management group"
  enforce                    = true
  location                   = ["UAE North"]
}

# 7. Configure Storage Accounts Disable Public Network Access Policy
module "configure_storage_accounts_disable_public_network_access" {
  source = "../../../../module/azure/policy/configure-storage-accounts-disable-public-network-access"
  
  management_group_id    = data.azurerm_management_group.alef.id
  description            = "Configures storage accounts to disable public network access for improved security"
  location               = ["UAE North"]
  enforce                = true
  assignment_name        = "storage-disable-public"
  display_name           = "Modify: Disable public network access to Storage Accounts"
}

# 8. Email Notification Subscription Owner HSA Enabled Policy
module "email_notification_subscription_owner_hsa_enabled" {
  source = "../../../../module/azure/policy/email-notification-subscription-owner-hsa-enabled"
  
  management_group_id    = data.azurerm_management_group.alef.id
  assignment_name        = "email-notify-high"
  display_name           = "Audit: Email notification for high severity alerts"
  description            = "Audits whether email notification for high severity alerts is enabled for subscription owners"
  enforce                = false
  parameters             = jsonencode({
    "effect" = {
      "value" = "AuditIfNotExists"
    }
  })
}

# 9. Guest Accounts Owner Policy
module "guest_accounts_owner" {
  source = "../../../../module/azure/policy/guest-accounts-owner"
  
  management_group_id    = data.azurerm_management_group.alef.id
  description            = "Audits guest accounts with owner permissions on Azure resources to ensure they are removed"
  enforce                = true
  assignment_name        = "guest-accounts-owner"
  display_name           = "Guest accounts with owner permissions on Azure resources should be removed"
}

# 10. Key Vaults Soft Delete Enabled Policy
module "key_vaults_soft_delete_enabled" {
  source = "../../../../module/azure/policy/key-vaults-soft-delete-enabled"
  
  management_group_id    = data.azurerm_management_group.alef.id
  description            = "Audits whether Key Vaults have soft delete enabled for data protection"
  enforce                = true
  assignment_name        = "keyvault-softdelete"
  display_name           = "Key vaults should have soft delete enabled"
}

# 11. Keys Rotation Policy
module "keys_rotation_policy" {
  source = "../../../../module/azure/policy/keys-rotation-policy"
  
  management_group_id    = data.azurerm_management_group.alef.id
  assignment_name        = "key-rotation"
  display_name           = "Keys should have a rotation policy ensuring that their rotation is scheduled within the specified number of days after creation"
  description            = "Audits key rotation policy compliance for keys in Key Vault"
  enforce                = true
}

# 12. Network Interfaces Disable IP Forwarding Policy
module "network_interfaces_disable_ip_forwarding" {
  source = "../../../../module/azure/policy/network-interfaces-disable-IP-forwarding"
  
  management_group_id    = data.azurerm_management_group.alef.id
  description            = "Denies creation of network interfaces with IP forwarding enabled for security"
  location               = ["UAE North"]
  enforce                = true
  assignment_name        = "nics-disable-ip"
  display_name           = "Deny: Network interfaces should disable IP forwarding"
}

# 13. Require Multiple Tags Policy
module "require_multiple_tags_policy" {
  source = "../../../../module/azure/policy/require-multiple-tags"
  
  policy_definition_name = "RequireMultipleTags"
  management_group_id    = data.azurerm_management_group.alef.id
  policy_display_name    = "Require Multiple Specific Tags"
  policy_description     = "Enforces that all resources have the required tags: Purpose, Owner, Build, Environment, Data, CrownJewel, BIA, and Created"
  
  assignment_name        = "Require-Multiple-Tags"
  assignment_display_name = "Require Multiple Specific Tags"
  assignment_description  = "Enforces all required tags on all resources"
  
  # Tag names - using hardcoded values
  purpose_tag_name      = "Purpose"
  owner_tag_name        = "Owner"
  build_tag_name        = "Build"
  environment_tag_name  = "Environment"
  data_tag_name         = "Data"
  crown_jewel_tag_name  = "CrownJewel"
  bia_tag_name          = "BIA"
  created_tag_name      = "Created"
  
  # Exclusions (not_scopes) for managed resources and specific subscriptions
  not_scopes = [
    "/subscriptions/9ce8b08d-fae4-485e-a373-51ffe82ee68a/resourcegroups/mc_rg-nprd_aks-nprd_uaenorth",  # AKS managed resource group
    "/subscriptions/f5e641ef-308f-4c55-b069-1a5b10733fc6",  # sub-connectivity
    "/subscriptions/843c0b86-b0e0-4477-8a7c-e0d4009f8002",  # sub-qa
    "/subscriptions/2d6b8851-e7a8-4937-bd33-503e6f5e87a4",  # sub-bigdata
  ]
  
  # Exclude resource types that don't support tags (Azure limit: 50 max per selector)
  # Top priority: Most commonly used non-taggable resources in this environment
  excluded_resource_types = [
    # Network Resources (Critical - most common in environment)
    "Microsoft.Network/virtualNetworks/virtualNetworkPeerings",
    "Microsoft.Network/networkSecurityGroups/securityRules",
    "Microsoft.Network/routeTables/routes",
    "Microsoft.Network/loadBalancers/backendAddressPools",
    "Microsoft.Network/loadBalancers/inboundNatRules",
    "Microsoft.Network/applicationGateways/httpListeners",
    "Microsoft.Network/applicationGateways/requestRoutingRules",
    
    # ServiceBus Sub-resources (Used in environment)
    "Microsoft.ServiceBus/namespaces/topics",
    "Microsoft.ServiceBus/namespaces/queues",
    "Microsoft.ServiceBus/namespaces/topics/subscriptions",
    
    # Data Factory Sub-resources
    "Microsoft.DataFactory/pipelines",
    
    # Database Sub-resources (MySQL/MariaDB in use)
    "Microsoft.DBforMariaDB/servers/privateEndpointConnections",
    "Microsoft.DBforMariaDB/servers/virtualNetworkRules",
    "Microsoft.DBforMySQL/connections"
  ]
}

# 14. SQL Server Auditing Policy
module "sql_server_auditing" {
  source = "../../../../module/azure/policy/sql-server-auditing"
  
  management_group_id            = data.azurerm_management_group.alef.id
  assignment_name                = "sql-audit"
  assignment_display_name        = "SQL servers should have auditing enabled"
  assignment_description         = "Automatically configures SQL servers to have auditing enabled for security compliance"
  storage_accounts_resource_group = "rg-terraform"
  location                       = "UAE North"
}

# 15. SQL Database Infrastructure Encryption Policy
module "sql_database_ie" {
  source = "../../../../module/azure/policy/sql-database-ie"
  
  management_group_id        = data.azurerm_management_group.alef.id
  assignment_name            = "sql-ie"
  assignment_display_name    = "SQL Database should have Infrastructure Encryption enabled"
  assignment_description     = "Denies SQL databases that don't have Transparent Data Encryption enabled for data protection"
}

# 16. SQL Database Advanced Threat Protection Policy
module "sql_database_advance_threat_protect" {
  source = "../../../../module/azure/policy/sql-database-advance-threat-protect"
  
  management_group_id        = data.azurerm_management_group.alef.id
  assignment_name            = "sql-adv-threat-protect"
  assignment_display_name    = "SQL Database should have Advanced Threat Protection enabled"
  assignment_description     = "Automatically configures SQL databases to have Advanced Threat Protection enabled for security monitoring"
  location                   = "UAE North"
}

# 17. Users Authenticate Multi Factor Policy
module "users_authenticate_multi_factor" {
  source = "../../../../module/azure/policy/users-authenticate-multi-factor"
  
  management_group_id    = data.azurerm_management_group.alef.id
  description            = "Audits whether users must authenticate with multi-factor authentication to delete resources"
  assignment_name        = "mfa-required-to-delete"
  display_name           = "[Preview] Require MFA to delete resources"
}

# 18. Network Interfaces Should Not Have Public IP Policy
module "network_interfaces_no_public_ip" {
  source = "../../../../module/azure/policy/network-interfaces-no-public-ip"
  
  management_group_id    = data.azurerm_management_group.alef.id
  description            = "Denies creation of network interfaces with public IP addresses for security"
  location               = ["UAE North"]
  enforce                = true
  assignment_name        = "nics-no-public-ip"
  display_name           = "Deny: Network interfaces should not have public IP addresses"
}

# 19. Disable Subscription Creation at Root Tenant Group Policy
module "disable_subscription_creation" {
  source = "../../../../module/azure/policy/disable-subscription-creation"
  
  policy_name             = "DisableSubscriptionCreation"
  management_group_id     = data.azurerm_management_group.alef.id
  policy_display_name     = "Disable Subscription Creation"
  policy_description      = "Denies the creation of new subscriptions at the Root Tenant Group level for governance control"
  
  assignment_name         = "disable-sub-creation"
  assignment_display_name = "Deny: Disable Subscription Creation"
  enforcement_mode        = "Default"
}

# ==============================================================================
# POLICY EXEMPTIONS
# ==============================================================================
# NOTE: Exemptions are commented out for initial deployment
# DEPLOYMENT STEPS:
# 1. Apply this configuration WITHOUT exemptions (policies only)
# 2. Wait 10-15 minutes for policies to propagate
# 3. Uncomment exemptions below and apply again

/*
# Exemption 1: Allowed Locations - rg-ina (Resource Group Level)
module "exemption_allowed_locations_rg_ina" {
  source = "../../../../module/azure/policy/exemptions/resource-group-exemption"

  exemption_name                        = "AllowedLocationsRgIna"
  resource_group_name                   = "rg-ina"
  policy_assignment_name                = "Allowed-Locations"
  policy_assignment_management_group_id = "/providers/Microsoft.Management/managementGroups/rgms_alefeducation"
  exemption_category                    = "Waiver"
  display_name                          = "Allow Indonesia Central for rg-ina"
  description                           = "Exempts rg-ina resource group to allow deployment of resources in Indonesia Central region"
  
  depends_on = [module.allowed_locations]
}

# Exemption 2: Allowed Locations - sub-ina (Subscription Level)
module "exemption_allowed_locations_sub_ina" {
  source = "../../../../module/azure/policy/exemptions/subscription-exemption"
  
  exemption_name                        = "AllowedLocationsSubIna"
  subscription_id                       = "f6a75c5b-d9c7-474f-9e83-a8c61d180862"
  policy_assignment_name                = "Allowed-Locations"
  policy_assignment_management_group_id = "/providers/Microsoft.Management/managementGroups/rgms_alefeducation"
  exemption_category                    = "Waiver"
  display_name                          = "Allow Indonesia Central for sub-ina"
  description                           = "Exempts sub-ina subscription to allow deployment of resources in Indonesia Central region"
  
  depends_on = [module.allowed_locations]
}

# Exemption 3: Network IP Forwarding - sub-connectivity
module "exemption_ip_forwarding_sub_connectivity" {
  source = "../../../../module/azure/policy/exemptions/subscription-exemption"
  
  exemption_name                        = "NetworkIPForwardingSubConnectivity"
  subscription_id                       = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  policy_assignment_name                = "nics-disable-ip"
  policy_assignment_management_group_id = "/providers/Microsoft.Management/managementGroups/rgms_alefeducation"
  exemption_category                    = "Waiver"
  display_name                          = "Allow IP Forwarding for Firewall NICs in sub-connectivity"
  description                           = "Exempts sub-connectivity subscription to allow IP forwarding for firewall network interfaces"
  
  depends_on = [module.network_interfaces_disable_ip_forwarding]
}

# Exemption 4: Network IP Forwarding - sub-itops_connectivity
module "exemption_ip_forwarding_sub_itops_connectivity" {
  source = "../../../../module/azure/policy/exemptions/subscription-exemption"
  
  exemption_name                        = "NetworkIPForwardingSubItopsConnectivity"
  subscription_id                       = "64957eeb-4f72-4221-b879-27e3841ec817"
  policy_assignment_name                = "nics-disable-ip"
  policy_assignment_management_group_id = "/providers/Microsoft.Management/managementGroups/rgms_alefeducation"
  exemption_category                    = "Waiver"
  display_name                          = "Allow IP Forwarding for network infrastructure in sub-itops_connectivity"
  description                           = "Exempts sub-itops_connectivity subscription to allow IP forwarding for network infrastructure"
  
  depends_on = [module.network_interfaces_disable_ip_forwarding]
}

# Exemption 5: Network Public IP - sub-connectivity
module "exemption_public_ip_sub_connectivity" {
  source = "../../../../module/azure/policy/exemptions/subscription-exemption"
  
  exemption_name                        = "NetworkPublicIPSubConnectivity"
  subscription_id                       = "f5e641ef-308f-4c55-b069-1a5b10733fc6"
  policy_assignment_name                = "nics-no-public-ip"
  policy_assignment_management_group_id = "/providers/Microsoft.Management/managementGroups/rgms_alefeducation"
  exemption_category                    = "Waiver"
  display_name                          = "Allow Public IP for Firewall and Gateway NICs in sub-connectivity"
  description                           = "Exempts sub-connectivity subscription to allow public IP addresses for firewall and gateway network interfaces"
  
  depends_on = [module.network_interfaces_no_public_ip]
}

# Exemption 6: Network Public IP - sub-itops_connectivity
module "exemption_public_ip_sub_itops_connectivity" {
  source = "../../../../module/azure/policy/exemptions/subscription-exemption"
  
  exemption_name                        = "NetworkPublicIPSubItopsConnectivity"
  subscription_id                       = "64957eeb-4f72-4221-b879-27e3841ec817"
  policy_assignment_name                = "nics-no-public-ip"
  policy_assignment_management_group_id = "/providers/Microsoft.Management/managementGroups/rgms_alefeducation"
  exemption_category                    = "Waiver"
  display_name                          = "Allow Public IP for network infrastructure in sub-itops_connectivity"
  description                           = "Exempts sub-itops_connectivity subscription to allow public IP addresses for network infrastructure"
  
  depends_on = [module.network_interfaces_no_public_ip]
}
*/