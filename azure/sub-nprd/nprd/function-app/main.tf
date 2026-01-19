data "azurerm_resource_group" "rg_nprd" {
  name = "rg-nprd"
}

data "azurerm_virtual_network" "vnet_nprd" {
  name                = "vnet-nprd"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

data "azurerm_subnet" "func_outbound" {
  name                 = "subnet-fapp"
  virtual_network_name = data.azurerm_virtual_network.vnet_nprd.name
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
}

data "azurerm_subnet" "func_inbound" {
  name                 = "subnet-iaas"
  virtual_network_name = data.azurerm_virtual_network.vnet_nprd.name
  resource_group_name  = data.azurerm_resource_group.rg_nprd.name
}

data "azurerm_storage_account" "sa" {
  name                = "nprdsafunctionapp"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

# Data source for Function App DNS zone
data "azurerm_private_dns_zone" "funcapp_dns_zone" {
  name                = "privatelink.azurewebsites.net"
  resource_group_name = "rg-nprod"
  provider            = azurerm.dns_nprod
}
data "azurerm_storage_account" "nprdsalog" {
  name                = "nprdsalog"
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
}

# Shared Service Plan for all Function Apps
module "shared_service_plan" {
  source = "../../../../module/azure/service-plan"

  # Core
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  location            = data.azurerm_resource_group.rg_nprd.location
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }

  # Service Plan
  service_plan_name = "asp-nprd-functionapp"
  os_type           = "Linux"
  sku_name          = "P0v3"
}

# Data source to reference existing Log Analytics Workspace
data "azurerm_log_analytics_workspace" "global_workspace" {
  provider            = azurerm.law_monitoring
  name                = "law-global"
  resource_group_name = "rg-monitoring"
}

###################    1   #############################
# alef-assignments-nprd-transfer-poc (Python 3.11)
module "alef-assignments-nprd-transfer-poc" {
  source = "../../../../module/azure/function-app"

  depends_on = [module.shared_service_plan]

  # Core
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  location            = data.azurerm_resource_group.rg_nprd.location
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }

  # Service Plan
  service_plan_id = module.shared_service_plan.service_plan_id

  # Log Analytics Integration
  storage_account_id_sa = data.azurerm_storage_account.nprdsalog.id
  application_insights_enabled = true
  application_insights_name    = "ai-nprd-assignments-nprd-transfer-poc"

  # Function App
  function_app_name             = "func-alef-nprd-assignments-nprd-transfer-poc"
  https_only                    = true
  identity_type                 = "SystemAssigned"
  public_network_access_enabled = false

  # Storage
  storage_account_name           = data.azurerm_storage_account.sa.name
  storage_account_id             = data.azurerm_storage_account.sa.id
  storage_account_connection_string = data.azurerm_storage_account.sa.primary_connection_string
  storage_uses_managed_identity  = false

  # Site config & stack
  vnet_route_all_enabled      = true
  functions_worker_runtime    = "python"
  python_version              = "3.11"
  website_run_from_package    = "1"
  azurewebjobsstorage_credential = "managedidentity"

  # App settings - preserve existing configuration
  app_settings = {}

  # VNet Integration (Swift) — outbound traffic subnet
  vnet_outbound_subnet_id = data.azurerm_subnet.func_outbound.id
}

# Private Endpoint ModuleS
module "pe-alef-assignments-nprd-transfer-poc" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  subnet_id           = data.azurerm_subnet.func_inbound.id

  # Private Endpoint target
  target_resource_id = module.alef-assignments-nprd-transfer-poc.function_app_id

  # Endpoints config
  endpoints = {
    funcapp-pe = {
      endpoint_name    = "pe-nprd-alef-assignments-nprd-transfer-poc"
      connection_name  = "pe-conn-alef-assignments-nprd-transfer-poc"
      subresource_name = "sites"

      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.funcapp_dns_zone.id
      }
    }
  }
}
#########################################################

# ####################    2   #############################
# alef-assignments-nprd-transfer (Python 3.11)
module "alef-assignments-nprd-transfer" {
  source = "../../../../module/azure/function-app"

  depends_on = [module.shared_service_plan]

  # Core
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  location            = data.azurerm_resource_group.rg_nprd.location
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }

  # Service Plan
  service_plan_id = module.shared_service_plan.service_plan_id

  # Log Analytics Integration
  storage_account_id_sa = data.azurerm_storage_account.sa.id
  application_insights_enabled = true
  application_insights_name    = "ai-nprd-assignments-nprd-transfer"

  # Function App
  function_app_name             = "func-alef-assignment-nprd-transfer"
  https_only                    = true
  identity_type                 = "SystemAssigned"
  public_network_access_enabled = false

  # Storage
  storage_account_name           = data.azurerm_storage_account.sa.name
  storage_account_id             = data.azurerm_storage_account.sa.id
  storage_account_connection_string = data.azurerm_storage_account.sa.primary_connection_string
  storage_uses_managed_identity  = false

  # Site config & stack
  vnet_route_all_enabled      = true
  functions_worker_runtime    = "python"
  python_version              = "3.11"
  website_run_from_package    = "1"
  azurewebjobsstorage_credential = "managedidentity"

  # App settings
  # App settings - preserve existing configuration
  app_settings = {}

  # VNet Integration (Swift) — outbound traffic subnet
  vnet_outbound_subnet_id = data.azurerm_subnet.func_outbound.id
}

# Private Endpoint Module
module "pe-alef-assignments-nprd-transfer" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  subnet_id           = data.azurerm_subnet.func_inbound.id

  # Private Endpoint target
  target_resource_id = module.alef-assignments-nprd-transfer.function_app_id

  # Endpoints config
  endpoints = {
    funcapp-pe = {
      endpoint_name    = "pe-nprd-alef-assignments-nprd-transfer"
      connection_name  = "pe-conn-alef-assignments-nprd-transfer"
      subresource_name = "sites"

      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.funcapp_dns_zone.id
      }
    }
  }
}
#############################################################################

###################    3   #############################
# assignment-orphan-files-cleanup (Nodejs22)
module "assignment-orphan-files-cleanup" {
  source = "../../../../module/azure/function-app"

  depends_on = [module.shared_service_plan]

  # Core
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  location            = data.azurerm_resource_group.rg_nprd.location
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }

  # Service Plan
  service_plan_id = module.shared_service_plan.service_plan_id

  # Log Analytics Integration
  storage_account_id_sa = data.azurerm_storage_account.sa.id  
  application_insights_enabled = true
  application_insights_name    = "ai-nprd-assignment-orphan-files-cleanup"

  # Function App
  function_app_name             = "func-alef-nprd-assignment-orphan-files-cleanup"
  https_only                    = true
  identity_type                 = "SystemAssigned"
  public_network_access_enabled = false

  # Storage
  storage_account_name           = data.azurerm_storage_account.sa.name
  storage_account_id             = data.azurerm_storage_account.sa.id
  storage_account_connection_string = data.azurerm_storage_account.sa.primary_connection_string
  storage_uses_managed_identity  = false

  # Site config & stack
  vnet_route_all_enabled      = true
  functions_worker_runtime    = "node"
  node_version                = "22"
  website_run_from_package    = "1"
  azurewebjobsstorage_credential = "managedidentity"

  # App settings
  # App settings - preserve existing configuration
  app_settings = {}

  # VNet Integration (Swift) — outbound traffic subnet
  vnet_outbound_subnet_id = data.azurerm_subnet.func_outbound.id
}

# Private Endpoint Module
module "pe-assignment-orphan-files-cleanup" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  subnet_id           = data.azurerm_subnet.func_inbound.id

  # Private Endpoint target
  target_resource_id = module.assignment-orphan-files-cleanup.function_app_id

  # Endpoints config
  endpoints = {
    funcapp-pe = {
      endpoint_name    = "pe-nprd-assignment-orphan-files-cleanup"
      connection_name  = "pe-conn-assignment-orphan-files-cleanup"
      subresource_name = "sites"

      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.funcapp_dns_zone.id
      }
    }
  }
}
#############################################################################

####################    4   #############################
# validateJwt (Nodejs22)
module "validateJwt" {
  source = "../../../../module/azure/function-app"

  depends_on = [module.shared_service_plan]

  # Core
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  location            = data.azurerm_resource_group.rg_nprd.location
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }

  # Service Plan
  service_plan_id = module.shared_service_plan.service_plan_id

  # Log Analytics Integration
  storage_account_id_sa = data.azurerm_storage_account.sa.id
  application_insights_enabled = true
  application_insights_name    = "ai-nprd-validateJwt"

  # Function App
  function_app_name             = "func-alef-nprd-validateJwt"
  https_only                    = true
  identity_type                 = "SystemAssigned"
  public_network_access_enabled = false

  # Storage
  storage_account_name           = data.azurerm_storage_account.sa.name
  storage_account_id             = data.azurerm_storage_account.sa.id
  storage_account_connection_string = data.azurerm_storage_account.sa.primary_connection_string
  storage_uses_managed_identity  = false

  # Site config & stack
  vnet_route_all_enabled      = true
  functions_worker_runtime    = "node"
  node_version                = "22"
  website_run_from_package    = "1"
  azurewebjobsstorage_credential = "managedidentity"

  # App settings - only specify what we want to add, let existing settings remain
  app_settings = {
    # Only add FUNCTIONS_WORKER_RUNTIME if not already present
    FUNCTIONS_WORKER_RUNTIME = "node"
  }

  # VNet Integration (Swift) — outbound traffic subnet
  vnet_outbound_subnet_id = data.azurerm_subnet.func_outbound.id
}

# Private Endpoint Module
module "pe-validateJwt" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  subnet_id           = data.azurerm_subnet.func_inbound.id

  # Private Endpoint target
  target_resource_id = module.validateJwt.function_app_id

  # Endpoints config
  endpoints = {
    funcapp-pe = {
      endpoint_name    = "pe-nprd-validateJwt"
      connection_name  = "pe-conn-validateJwt"
      subresource_name = "sites"

      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.funcapp_dns_zone.id
      }
    }
  }
}
#############################################################################

####################    5   #############################
# fileshare-edge (Python 3.11)
module "fileshare-edge" {
  source = "../../../../module/azure/function-app"

  depends_on = [module.shared_service_plan]

  # Core
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  location            = data.azurerm_resource_group.rg_nprd.location
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }

  # Service Plan
  service_plan_id = module.shared_service_plan.service_plan_id

  # Log Analytics Integration
  storage_account_id_sa = data.azurerm_storage_account.sa.id  
  application_insights_enabled = true
  application_insights_name    = "ai-nprd-fileshare-edge"

  # Function App
  function_app_name             = "func-alef-nprd-fileshare-edge"
  https_only                    = true
  identity_type                 = "SystemAssigned"
  public_network_access_enabled = false

  # Storage
  storage_account_name           = data.azurerm_storage_account.sa.name
  storage_account_id             = data.azurerm_storage_account.sa.id
  storage_account_connection_string = data.azurerm_storage_account.sa.primary_connection_string
  storage_uses_managed_identity  = false

  # Site config & stack
  vnet_route_all_enabled      = true
  functions_worker_runtime    = "python"
  python_version              = "3.11"
  website_run_from_package    = "1"
  azurewebjobsstorage_credential = "managedidentity"

  # App settings
  # App settings - preserve existing configuration
  app_settings = {}

  # VNet Integration (Swift) — outbound traffic subnet
  vnet_outbound_subnet_id = data.azurerm_subnet.func_outbound.id
}

# Private Endpoint Module
module "pe-fileshare-edge" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  subnet_id           = data.azurerm_subnet.func_inbound.id

  # Private Endpoint target
  target_resource_id = module.fileshare-edge.function_app_id

  # Endpoints config
  endpoints = {
    funcapp-pe = {
      endpoint_name    = "pe-nprd-fileshare-edge"
      connection_name  = "pe-conn-fileshare-edge"
      subresource_name = "sites"

      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.funcapp_dns_zone.id
      }
    }
  }
}
#############################################################################

####################    6   #############################
# assignment-jwt-verification (nodejs22)
module "assignment-jwt-verification" {
  source = "../../../../module/azure/function-app"

  depends_on = [module.shared_service_plan]

  # Core
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  location            = data.azurerm_resource_group.rg_nprd.location
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }

  # Service Plan
  service_plan_id = module.shared_service_plan.service_plan_id

  # Log Analytics Integration
  storage_account_id_sa = data.azurerm_storage_account.sa.id  
  application_insights_enabled = true
  application_insights_name    = "ai-nprd-assignment-jwt-verification"

  # Function App
  function_app_name             = "func-alef-nprd-assignment-jwt-verification"
  https_only                    = true
  identity_type                 = "SystemAssigned"
  public_network_access_enabled = false

  # Storage
  storage_account_name           = data.azurerm_storage_account.sa.name
  storage_account_id             = data.azurerm_storage_account.sa.id
  storage_account_connection_string = data.azurerm_storage_account.sa.primary_connection_string
  storage_uses_managed_identity  = false

  # Site config & stack
  vnet_route_all_enabled      = true
  functions_worker_runtime    = "node"
  node_version                = "22"
  website_run_from_package    = "1"
  azurewebjobsstorage_credential = "managedidentity"

  # App settings
  # App settings - preserve existing configuration
  app_settings = {}

  # VNet Integration (Swift) — outbound traffic subnet
  vnet_outbound_subnet_id = data.azurerm_subnet.func_outbound.id
}

# Private Endpoint Module
module "pe-assignment-jwt-verification" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  subnet_id           = data.azurerm_subnet.func_inbound.id

  # Private Endpoint target
  target_resource_id = module.assignment-jwt-verification.function_app_id

  # Endpoints config
  endpoints = {
    funcapp-pe = {
      endpoint_name    = "pe-nprd-assignment-jwt-verification"
      connection_name  = "pe-conn-assignment-jwt-verification"
      subresource_name = "sites"

      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.funcapp_dns_zone.id
      }
    }
  }
}
#############################################################################

####################    7   #############################
# marketplace-fileshare-edge (Python 3.11)
module "marketplace-fileshare-edge" {
  source = "../../../../module/azure/function-app"

  depends_on = [module.shared_service_plan]

  # Core
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  location            = data.azurerm_resource_group.rg_nprd.location
  tags = {
    Purpose     = "nonprod-infrastructure"
    Owner       = "operations"
    Build       = "IAC"
    Environment = "Non-Production"
    Data        = "Non-PII"
    CrownJewel  = "Yes"
    ModifiedBy  = "OpenTofu"
    BIA         = "Medium"
  }

  # Service Plan
  service_plan_id = module.shared_service_plan.service_plan_id

  # Log Analytics Integration
  storage_account_id_sa = data.azurerm_storage_account.sa.id  
  application_insights_enabled = true
  application_insights_name    = "ai-nprd-marketplace-fileshare-edge"

  # Function App
  function_app_name             = "func-alef-nprd-marketplace-fileshare-edge"
  https_only                    = true
  identity_type                 = "SystemAssigned"
  public_network_access_enabled = false

  # Storage
  storage_account_name           = data.azurerm_storage_account.sa.name
  storage_account_id             = data.azurerm_storage_account.sa.id
  storage_account_connection_string = data.azurerm_storage_account.sa.primary_connection_string
  storage_uses_managed_identity  = false

  # Site config & stack
  vnet_route_all_enabled      = true
  functions_worker_runtime    = "python"
  python_version                = "3.11"
  website_run_from_package    = "1"
  azurewebjobsstorage_credential = "managedidentity"
  
  # App settings
  # App settings - preserve existing configuration
  app_settings = {}

  # VNet Integration (Swift) — outbound traffic subnet
  vnet_outbound_subnet_id = data.azurerm_subnet.func_outbound.id
}

# Private Endpoint Module
module "pe-marketplace-fileshare-edge" {
  source = "../../../../module/azure/private-endpoint"

  # Required by module
  location            = data.azurerm_resource_group.rg_nprd.location
  resource_group_name = data.azurerm_resource_group.rg_nprd.name
  subnet_id           = data.azurerm_subnet.func_inbound.id

  # Private Endpoint target
  target_resource_id = module.marketplace-fileshare-edge.function_app_id

  # Endpoints config
  endpoints = {
    funcapp-pe = {
      endpoint_name    = "pe-nprd-marketplace-fileshare-edge"
      connection_name  = "pe-conn-marketplace-fileshare-edge"
      subresource_name = "sites"

      dns_zone_group = {
        group_name  = "default"
        dns_zone_id = data.azurerm_private_dns_zone.funcapp_dns_zone.id
      }
    }
  }
}
#############################################################################
