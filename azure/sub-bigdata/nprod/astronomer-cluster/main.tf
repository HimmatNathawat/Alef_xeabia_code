data "azurerm_key_vault" "alef_bg" {
  name                = "kv-bg-nprod"
  resource_group_name = "rg-bg-nprod"
}

data "azurerm_key_vault_secret" "astronomer_token" {
  name         = "astronomer-token"
  key_vault_id = data.azurerm_key_vault.alef_bg.id
}

data "azurerm_key_vault_secret" "organization_id" {
  name         = "organization-id"
  key_vault_id = data.azurerm_key_vault.alef_bg.id
}

# ------------------------------------------------------------
# Astronomer Cluster Definition
# ------------------------------------------------------------
module "astro_cluster" {
  source = "../../../../module/azure/astronomer-cluster"

  enable_cluster        = true
  enable_deployment     = false # Disables deployment in this block
  create_workspace      = false # Already exists
  existing_workspace_id = "cmhkf2ioo09th01jgqe2n45zp"

  cluster_name             = "astronomer-bigdata-nprod"
  cluster_region           = "uaenorth"
  cluster_vpc_subnet_range = "10.152.0.0/20"
  cluster_type             = "DEDICATED"

  # Dummy values for required deployment variables to pass validation
  workspace_name         = "bigdata"
  workspace_description  = "Workspace for Azure deployments"
  deployment_name        = "cluster-management"
  deployment_description = "N/A"
  contact_emails         = ["ramana.satyavolu@alefeducation.com"]
}

# ------------------------------------------------------------
# Development Deployment
# ------------------------------------------------------------
module "astro_dev" {
  source = "../../../../module/azure/astronomer-cluster"

  enable_cluster        = false # Uses existing cluster
  enable_deployment     = true
  create_workspace      = false
  existing_workspace_id = "cmhkf2ioo09th01jgqe2n45zp"
  cluster_id            = module.astro_cluster.cluster_id

  workspace_name        = "bigdata"
  workspace_description = "Workspace for Azure deployments"
  contact_emails        = ["ramana.satyavolu@alefeducation.com"]

  deployment_name        = "dev"
  deployment_description = "Astronomer Airflow deployment on Azure - Dev"
  azure_region           = "uaenorth"

  airflow_version      = "12.4.0"
  deployment_type      = "DEDICATED"
  is_high_availability = false
  is_development_mode  = true
  enable_alerts        = true

  resource_quota_cpu      = "3"
  resource_quota_memory   = "6Gi"
  default_task_pod_cpu    = "1"
  default_task_pod_memory = "2Gi"

  astro_machine      = "A10"
  worker_concurrency = 8
  min_worker_count   = 1
  max_worker_count   = 4

  hibernation_schedules = [
    {
      description       = "Hibernate on UTC non-business hours"
      hibernate_at_cron = "0 15 * * 1-5"
      wake_at_cron      = "0 12 * * 1-5"
      is_enabled        = true
    }
  ]

  hibernation_override = {
    is_hibernating = false
  }

  environment_variables = [
    { key = "AIRFLOW__CORE__LOAD_EXAMPLES", value = "False", is_secret = false },
    { key = "ENVIRONMENT", value = "dev", is_secret = false }
  ]
}

# ------------------------------------------------------------
# Pre-Production Deployment
# ------------------------------------------------------------
module "astro_preprod" {
  source = "../../../../module/azure/astronomer-cluster"

  enable_cluster        = false # Uses existing cluster
  enable_deployment     = true
  create_workspace      = false
  existing_workspace_id = "cmhkf2ioo09th01jgqe2n45zp"
  cluster_id            = module.astro_cluster.cluster_id

  workspace_name        = "bigdata"
  workspace_description = "Workspace for Azure deployments"
  contact_emails        = ["ramana.satyavolu@alefeducation.com"]

  airflow_version        = "12.4.0"
  deployment_name        = "pre-prod"
  deployment_description = "Astronomer Airflow deployment on Azure - Pre-Prod"
  azure_region           = "uaenorth"

  deployment_type      = "DEDICATED"
  is_high_availability = false
  is_development_mode  = true
  enable_alerts        = true

  resource_quota_cpu      = "3"
  resource_quota_memory   = "6Gi"
  default_task_pod_cpu    = "1"
  default_task_pod_memory = "2Gi"

  astro_machine      = "A20"
  worker_concurrency = 50
  min_worker_count   = 1
  max_worker_count   = 4

  hibernation_schedules = [
    {
      description       = "Hibernate on UTC non-business hours"
      hibernate_at_cron = "0 15 * * 1-5"
      wake_at_cron      = "0 4 * * 1-5"
      is_enabled        = true
    }
  ]

  environment_variables = [
    { key = "AIRFLOW__CORE__LOAD_EXAMPLES", value = "False", is_secret = false },
    { key = "ENVIRONMENT", value = "pre-prod", is_secret = false }
  ]
}
