locals {
  tags = {
    Purpose     = "splunk-connector-bigdata-nonprod"
    Owner       = "falcons"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "Medium"
    ModifiedBy  = "OpenTofu"
  }

  app_settings = {
    "AcrUseManagedIdentityCreds"         = "true"
    "ENV"                                = "qa"
    "WEBSITE_HEALTHCHECK_MAXPINGFAILURE" = "3"
    "LOG_LEVEL"                          = "DEBUG"
    "WEBSITE_SKIP_RUNNING_KUDUAGENT"     = "0"
  }
}

# ---------------------------------------------------------------------------
# Resource Group lookup
# ---------------------------------------------------------------------------
data "azurerm_resource_group" "rg_bg_nprod" {
  name = "rg-bg-nprod"
}

data "azurerm_storage_account" "salogbgnprod" {
  name                = "salogbgnprod"
  resource_group_name = data.azurerm_resource_group.rg_bg_nprod.name
}

data "azurerm_virtual_network" "vnet_bg_nprod" {
  name                = "vnet-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_bg_nprod.name
}

data "azurerm_subnet" "subnet_webapp_outbound" {
  name                 = "subnet-webapp"
  virtual_network_name = data.azurerm_virtual_network.vnet_bg_nprod.name
  resource_group_name  = data.azurerm_resource_group.rg_bg_nprod.name
}

data "azurerm_subnet" "subnet_webapp_inbound" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_bg_nprod.name
  resource_group_name  = data.azurerm_resource_group.rg_bg_nprod.name
}

# Data source for Function App DNS zone
data "azurerm_private_dns_zone" "webapp_dns_zone" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.sub_conn
}

# look up the ACR in the other subscription
data "azurerm_container_registry" "target_acr" {
  provider            = azurerm.sub_nprd
  name                = "alefnprdcr"
  resource_group_name = "rg-nprd"
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.sub_conn
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

data "azurerm_log_analytics_workspace" "law_bg_nprod" {
  name                = "law-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_bg_nprod.name
}

module "linux_service_plan" {
  source = "../../../../module/azure/service-plan"

  # Core
  resource_group_name = data.azurerm_resource_group.rg_bg_nprod.name
  location            = data.azurerm_resource_group.rg_bg_nprod.location
  tags                = local.tags

  # Service Plan
  service_plan_name = "asp-splunk-connector-bg-nprod"
  os_type           = "Linux"
  sku_name          = "P0v3"
}

# ---------------------------------------------------------------------------
# Call the Web App Module for Splunk Connector
# ---------------------------------------------------------------------------
module "splunk_connector_webapp" {
  source = "../../../../module/azure/web-app-container"

  depends_on = [module.linux_service_plan]

  # Basic
  app_name            = "splunk-connector-bg-nprod"
  resource_group_name = data.azurerm_resource_group.rg_bg_nprod.name
  location            = data.azurerm_resource_group.rg_bg_nprod.location
  service_plan_id     = module.linux_service_plan.service_plan_id

  public_network_access_enabled = false
  vnet_image_pull_enabled       = true

  # Container Image
  docker_registry_url      = "https://alefnprdcr.azurecr.io"
  docker_image_name        = "alef-kafka-splunk-connector:0.7.12"
  docker_registry_username = null
  docker_registry_password = null

  use_managed_identity_for_acr = true
  acr_id                       = data.azurerm_container_registry.target_acr.id

  # Runtime
  container_port  = 80
  startup_command = null
  app_settings    = local.app_settings

  # Health Check
  health_check_path                 = "/health"
  health_check_eviction_time_in_min = 5
  health_check_max_ping_failure     = 3
  ip_restriction_default_action     = "Deny"

  tags = local.tags

  # Networking
  vnet_integration_subnet_id             = data.azurerm_subnet.subnet_webapp_outbound.id
  virtual_network_backup_restore_enabled = true

  # Diagnostics
  enable_diagnostic_settings = true
  log_analytics_workspace_id = data.azurerm_log_analytics_workspace.law_bg_nprod.id
  # storage_account_id_sa      = data.azurerm_storage_account.salogbgnprod.id

  diagnostic_log_categories = [
    "AppServiceHTTPLogs",
    "AppServiceConsoleLogs",
    "AppServiceAppLogs",
    "AppServiceAuditLogs",
    "AppServiceIPSecAuditLogs",
    "AppServicePlatformLogs"
  ]

  diagnostic_metric_categories = [
    "AllMetrics"
  ]

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id
  slot_ids        = null

  alerts = {
    health_check_status = {
      enabled       = true
      threshold     = 1
      severity      = 1
      aggregation   = "Average"
      operator      = "LessThan"
      frequency     = "PT1M"
      window_size   = "PT5M"
      auto_mitigate = true
      description   = "Health check status alert for Splunk Connector Web App"
    }
    cpu_time = {
      enabled       = true
      threshold     = 1800
      severity      = 2
      aggregation   = "Total"
      operator      = "GreaterThan"
      frequency     = "PT1M"
      window_size   = "PT5M"
      auto_mitigate = true
      description   = "CPU time alert for Splunk Connector Web App"
    }
    average_memory_working_set = {
      enabled       = true
      threshold     = 1000
      severity      = 2
      aggregation   = "Average"
      operator      = "GreaterThan"
      frequency     = "PT1M"
      window_size   = "PT5M"
      auto_mitigate = true
      description   = "Average memory working set alert for Splunk Connector Web App"
    }
  }
}

# ---------------------------------------------------------------------------
# Call the Private Endpoint Module
# ---------------------------------------------------------------------------
module "pe-webapp-splunk-connector" {
  source = "../../../../module/azure/private-endpoint"

  location            = data.azurerm_resource_group.rg_bg_nprod.location
  resource_group_name = data.azurerm_resource_group.rg_bg_nprod.name
  subnet_id           = data.azurerm_subnet.subnet_webapp_inbound.id

  # Target: the Web App created above
  target_resource_id = module.splunk_connector_webapp.web_app_id

  endpoints = {
    webapp-pe = {
      endpoint_name    = "pe-splunk-connector-bg-nprod"
      connection_name  = "pe-conn-splunk-connector-bg-nprod"
      subresource_name = "sites"

      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.webapp_dns_zone.id
      }
    }
  }

  tags = local.tags
}
