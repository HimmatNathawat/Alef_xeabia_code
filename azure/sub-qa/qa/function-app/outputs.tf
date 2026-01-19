#########################################################
# CORE INFRASTRUCTURE OUTPUTS
#########################################################

output "resource_group" {
  description = "Resource group details for QA environment."
  value = {
    name     = data.azurerm_resource_group.rg_qa.name
    id       = data.azurerm_resource_group.rg_qa.id
    location = data.azurerm_resource_group.rg_qa.location
  }
}

output "virtual_network" {
  description = "Virtual network details for QA Function Apps."
  value = {
    name = data.azurerm_virtual_network.vnet_qa.name
    id   = data.azurerm_virtual_network.vnet_qa.id
  }
}

output "subnets" {
  description = "Subnets used for outbound (Swift) and inbound (PE) integration."
  value = {
    outbound = {
      name = data.azurerm_subnet.func_outbound.name
      id   = data.azurerm_subnet.func_outbound.id
    }
    inbound = {
      name = data.azurerm_subnet.func_inbound.name
      id   = data.azurerm_subnet.func_inbound.id
    }
  }
}

output "storage_account" {
  description = "Storage account linked to all Function Apps (no secrets exposed)."
  value = {
    name = data.azurerm_storage_account.sa.name
    id   = data.azurerm_storage_account.sa.id
  }
}

output "private_dns_zone" {
  description = "Private DNS zone used for Function App private endpoints."
  value = {
    name = data.azurerm_private_dns_zone.funcapp_dns_zone.name
    id   = data.azurerm_private_dns_zone.funcapp_dns_zone.id
  }
}

#########################################################
# SERVICE PLAN OUTPUTS
#########################################################

output "service_plan" {
  description = "Shared App Service Plan details used by all Function Apps."
  value = {
    id       = module.shared_service_plan.service_plan_id
    name     = "asp-qa-functionapp"
    os_type  = "Linux"
    sku_name = "P0v3"
  }
}

#########################################################
# FUNCTION APP OUTPUTS
#########################################################

output "function_apps_summary" {
  description = "List of all Function Apps with their IDs and names."
  value = {
    for key, app in module.function_apps :
    key => {
      id       = app.function_app_id
      name     = app.function_app_name
      runtime  = local.function_apps[key].runtime
      version  = local.function_apps[key].version
    }
  }
}

output "function_app_names" {
  description = "Flat list of all Function App names deployed."
  value       = [for app in module.function_apps : app.function_app_name]
}

output "function_app_ids" {
  description = "Flat list of all Function App IDs."
  value       = [for app in module.function_apps : app.function_app_id]
}

#########################################################
# DEPLOYMENT SUMMARY (READABLE SNAPSHOT)
#########################################################

output "deployment_summary" {
  description = "Human-readable summary of Function Apps and Private Endpoints."
  value = [
    for key, app in module.function_apps : {
      name               = app.function_app_name
      id                 = app.function_app_id
      runtime            = local.function_apps[key].runtime
      version            = local.function_apps[key].version
    }
  ]
}