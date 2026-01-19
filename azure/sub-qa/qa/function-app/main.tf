locals {
  function_apps = {
    file_service_image_conversion = {
      name                         = "file-service-image-conversion"
      runtime                      = "node"
      version                      = "22"
      storage_uses_managed_identity = false
    }
    file_transfer_function = {
      name                         = "file-transfer-function"
      runtime                      = "python"
      version                      = "3.11"
      storage_uses_managed_identity = true
    }
    alef_qa_assignments_orphan_files_cleanup = {
      name                         = "alef-qa-assignments-orphan-files-cleanup"
      runtime                      = "node"
      version                      = "22"
      storage_uses_managed_identity = true
    }
    alef_qa_assignments_s3_file_converter = {
      name                         = "alef-qa-assignments-s3-file-converter"
      runtime                      = "node"
      version                      = "22"
      storage_uses_managed_identity = false
    }
    cdn_transcoder = {
      name                         = "cdn-transcoder"
      runtime                      = "node"
      version                      = "22"
      storage_uses_managed_identity = true
    }
    validateJwt = {
      name                         = "validateJwt"
      runtime                      = "node"
      version                      = "22"
      storage_uses_managed_identity = true
    }
    assignment_jwt_verification = {
      name                         = "assignment-jwt-verification-qa"
      runtime                      = "node"
      version                      = "22"
      storage_uses_managed_identity = true
    }
    marketplace_fileshare_edge_function = {
      name                         = "marketplace-fileshare-edge-function"
      runtime                      = "python"
      version                      = "3.11"
      storage_uses_managed_identity = true
    }
    validate-jwt-qa = {
      name                         = "validate-jwt-qa"
      runtime                      = "node"
      version                      = "22"
      storage_uses_managed_identity = true
    }
    validateJwt-v20 = {
      name                         = "validateJwt-v20"
      runtime                      = "node"
      version                      = "22"
      storage_uses_managed_identity = true
    }
    fileshare_edge_function = {
      name                         = "fileshare-edge-function"
      runtime                      = "python"
      version                      = "3.11"
      storage_uses_managed_identity = true
    }
    marketplace_service_transfer_function = {
      name                         = "marketplace-service-transfer-function"
      runtime                      = "python"
      version                      = "3.11"
      storage_uses_managed_identity = true
    }
    generate_students_qr_pdfs = {
      name                         = "generate-students-qr-pdfs"
      runtime                      = "node"
      version                      = "22"
      storage_uses_managed_identity = true
    }
    es_cleanup = {
      name                         = "es-cleanup"
      runtime                      = "python"
      version                      = "3.11"
      storage_uses_managed_identity = false
    }
    logs_to_elasticsearch_journey_router_qa = {
      name                         = "logs-to-elasticsearch-journey-router-qa"
      runtime                      = "node"
      version                      = "22"
      storage_uses_managed_identity = false
    }
    qa_fortinet_firewall_initfunction = {
      name                         = "qa-fortinet-firewall-initfunction"
      runtime                      = "python"
      version                      = "3.11"
      storage_uses_managed_identity = false
    }
    qa_fortinet_firewall_imagefunction = {
      name                         = "qa-fortinet-firewall-imagefunction"
      runtime                      = "python"
      version                      = "3.11"
      storage_uses_managed_identity = false
    }
  }
}

data "azurerm_resource_group" "rg_qa" {
  name = "rg-qa"
}

data "azurerm_virtual_network" "vnet_qa" {
  name                = "vnet-qa"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
}

data "azurerm_subnet" "func_outbound" {
  name                 = "subnet-fapp"
  virtual_network_name = data.azurerm_virtual_network.vnet_qa.name
  resource_group_name  = data.azurerm_resource_group.rg_qa.name
}

data "azurerm_subnet" "func_inbound" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_qa.name
  resource_group_name  = data.azurerm_resource_group.rg_qa.name
}

data "azurerm_storage_account" "sa" {
  name                = "alefqasafunctionapp"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
}

# Data source for Function App DNS zone
data "azurerm_private_dns_zone" "funcapp_dns_zone" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.dns_nprod
}

data "azurerm_storage_account" "qasalog" {
  name                = "saqalogs"
  resource_group_name = data.azurerm_resource_group.rg_qa.name
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.sub_conn
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}

# Shared Service Plan for all Function Apps
module "shared_service_plan" {
  source = "../../../../module/azure/service-plan"

  # Core
  resource_group_name = data.azurerm_resource_group.rg_qa.name
  location            = data.azurerm_resource_group.rg_qa.location

  tags = {
    Purpose     = "qa-shared-app-service-plan"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "Function-App"
    ModifiedBy  = "OpenTofu"
  }

  # Service Plan
  service_plan_name = "asp-qa-functionapp"
  os_type           = "Linux"
  sku_name          = "P0v3"
}

#########################################################
# FUNCTION APP MODULE LOOP
#########################################################

module "function_apps" {
  for_each = local.function_apps
  source   = "../../../../module/azure/function-app"

  depends_on = [module.shared_service_plan]

  resource_group_name = data.azurerm_resource_group.rg_qa.name
  location            = data.azurerm_resource_group.rg_qa.location

  tags = {
    Purpose     = "qa-shared-app-service-plan"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "Function-App"
    ModifiedBy  = "OpenTofu"
  }

  service_plan_id = module.shared_service_plan.service_plan_id

  storage_account_id_sa        = data.azurerm_storage_account.qasalog.id
  application_insights_enabled = true
  application_insights_name    = "ai-${each.value.name}"

  function_app_name             = each.value.name
  https_only                    = true
  identity_type                 = "SystemAssigned"
  public_network_access_enabled = false

  storage_account_name              = data.azurerm_storage_account.sa.name
  storage_account_id                = data.azurerm_storage_account.sa.id
  storage_account_connection_string = data.azurerm_storage_account.sa.primary_connection_string
  storage_uses_managed_identity     = each.value.storage_uses_managed_identity

  vnet_route_all_enabled         = true
  functions_worker_runtime       = each.value.runtime
  node_version                   = each.value.runtime == "node" ? each.value.version : null
  python_version                 = each.value.runtime == "python" ? each.value.version : null
  website_run_from_package       = "1"
  azurewebjobsstorage_credential = "managedidentity"

  app_settings = {}

  vnet_outbound_subnet_id = data.azurerm_subnet.func_outbound.id

  # Alert Configuration
  enable_alerts   = true
  action_group_id = data.azurerm_monitor_action_group.alert_ag.id

  alerts = {
    app_down = { enabled = true, threshold = 50, severity = 1 }
    timeout = { enabled = true, threshold = 20, severity = 1 }
    memory_oom = { enabled = true, threshold = 950, severity = 1 }
    response_time_high = { enabled = true, threshold = 5, severity = 2 }
    throttling = { enabled = true, threshold = 100, severity = 2 }
    queue_backlog = { enabled = true, threshold = 1000, severity = 2 }
    exception_rate = { enabled = true, threshold = 10, severity = 1, frequency = "PT5M", window_size = "PT5M" }
    dependency_failures = { enabled = true, threshold = 25, severity = 1, frequency = "PT15M", window_size = "PT15M" }
    slow_requests = { enabled = true, severity = 2, frequency = "PT15M", window_size = "PT15M", alert_sensitivity = "Medium", evaluation_total_count = 4, evaluation_failure_count = 3 }
    low_availability = { enabled = true, threshold = 99, severity = 0, frequency = "PT5M", window_size = "PT5M" }
  }
}

#########################################################
# PRIVATE ENDPOINT MODULE LOOP
#########################################################

module "private_endpoints" {
  for_each = module.function_apps
  source   = "../../../../module/azure/private-endpoint"

  location            = data.azurerm_resource_group.rg_qa.location
  resource_group_name = data.azurerm_resource_group.rg_qa.name
  subnet_id           = data.azurerm_subnet.func_inbound.id

  target_resource_id = each.value.function_app_id

  endpoints = {
    funcapp-pe = {
      endpoint_name    = "pe-${each.key}"
      connection_name  = "pe-conn-${each.key}"
      subresource_name = "sites"

      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.funcapp_dns_zone.id
      }
    }
  }
}