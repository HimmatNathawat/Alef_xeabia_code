locals {
  function_apps = {
    anatt_demo_file_transfer_function = {
      name    = "anatt-demo-file-transfer-function"
      runtime = "python"
      version = "3.11"
    }
    demo_file_transfer_function = {
      name    = "demo-file-transfer-function"   
      runtime = "python"
      version = "3.11"
    }
    schools_file_transfer_function = {
      name    = "schools-file-transfer-function"
      runtime = "python"
      version = "3.11"
    }
    alef_schools_assignments_s3_file_converter = {
      name    = "alef-schools-assignments-s3-file-converter"
      runtime = "node"
      version = "18"
    }
    anatt_schools_file_transfer_function = {
      name    = "anatt-schools-file-transfer-function"
      runtime = "python"
      version = "3.11"
    }
    alef_demo_assignments_s3_file_converter = {
      name    = "alef-demo-assignments-s3-file-converter"
      runtime = "node"
      version = "18"
    }
    alef_schools_assignments_orphan_files_cleanup = {
      name    = "alef-schools-assignments-orphan-files-cleanup"
      runtime = "node"
      version = "18"
    }
    alef_demo_assignments_orphan_files_cleanup = {
      name    = "alef-demo-assignments-orphan-files-cleanup"
      runtime = "node"
      version = "18"
    }
  }
}


data "azurerm_resource_group" "rg_gcc" {
  name = "rg-gcc"
}

data "azurerm_virtual_network" "vnet_gcc" {
  name                = "vnet-gcc"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
}

data "azurerm_subnet" "func_outbound" {
  name                 = "subnet-fapp"
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
}

data "azurerm_subnet" "func_inbound" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_gcc.name
  resource_group_name  = data.azurerm_resource_group.rg_gcc.name
}

data "azurerm_storage_account" "sa" {
  name                = "gccsafunctionapp"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
}

# Data source for Function App DNS zone
data "azurerm_private_dns_zone" "funcapp_dns_zone" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = "rg-prod"
  provider            = azurerm.dns_prod
}

data "azurerm_storage_account" "gccsalog" {
  name                = "saloggcc"
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
}

data "azurerm_log_analytics_workspace" "gcc_log_analytics_workspace" {
  provider            = azurerm.global_shared
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

# Data source for Action Group (for alerts)
data "azurerm_monitor_action_group" "alert_ag" {
  provider            = azurerm.global_shared
  name                = "alert-action-group"
  resource_group_name = "rg-monitoring"
}
# Shared Service Plan for all Function Apps
module "shared_service_plan" {
  source = "../../../../module/azure/service-plan"

  # Core
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
  location            = data.azurerm_resource_group.rg_gcc.location

  tags = {
    Purpose     = "gcc-shared-functionapp"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "Function-App"
    ModifiedBy  = "OpenTofu"

    # REQUIRED BY POLICY
    Created = formatdate("YYYY-MM-DD", timestamp())
  }


  # Service Plan
  service_plan_name = "asp-gcc-functionapp"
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

  resource_group_name = data.azurerm_resource_group.rg_gcc.name
  location            = data.azurerm_resource_group.rg_gcc.location

  tags = {
    Purpose     = "gcc-shared-functionapp"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "Function-App"
    ModifiedBy  = "OpenTofu"

    # REQUIRED BY POLICY
    Created = formatdate("YYYY-MM-DD", timestamp())
  }



  service_plan_id = module.shared_service_plan.service_plan_id

  storage_account_id_sa        = data.azurerm_storage_account.gccsalog.id
  application_insights_enabled = true
  application_insights_name    = "func-gcc-${each.value.name}"
  log_analytics_workspace_id   = data.azurerm_log_analytics_workspace.gcc_log_analytics_workspace.id
  function_app_name             = each.value.name
  https_only                    = true
  identity_type                 = "SystemAssigned"
  public_network_access_enabled = false

  storage_account_name              = data.azurerm_storage_account.sa.name
  storage_account_id                = data.azurerm_storage_account.sa.id
  storage_account_connection_string = data.azurerm_storage_account.sa.primary_connection_string
  storage_uses_managed_identity     = false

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

  location            = data.azurerm_resource_group.rg_gcc.location
  resource_group_name = data.azurerm_resource_group.rg_gcc.name
  subnet_id           = data.azurerm_subnet.func_inbound.id

  target_resource_id = each.value.function_app_id

  endpoints = {
    funcapp-pe = {
      endpoint_name    = "pe-gcc-${each.key}"
      connection_name  = "pe-conn-${each.key}"
      subresource_name = "sites"

      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.funcapp_dns_zone.id
      }
    }
  }
   tags = {
    Purpose     = "gcc-shared-functionapp"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    BIA         = "High"
    Component   = "Function-App"
    ModifiedBy  = "OpenTofu"

    # REQUIRED BY POLICY
    Created = formatdate("YYYY-MM-DD", timestamp())
  }
}