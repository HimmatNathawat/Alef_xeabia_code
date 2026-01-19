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

  enable_cluster    = true
  enable_deployment = false # Disables deployment in this block
  create_workspace  = true  # New workspace

  cluster_name             = "astronomer-bigdata-prod"
  cluster_region           = "uaenorth"
  cluster_vpc_subnet_range = "10.152.16.0/20"
  cluster_type             = "DEDICATED"

  # Dummy values for required deployment variables to pass validation
  workspace_name         = "bigdata-prod"
  workspace_description  = "Workspace for Azure deployments"
  deployment_name        = "cluster-management"
  deployment_description = "N/A"
  contact_emails         = ["ramana.satyavolu@alefeducation.com"]
}

# ------------------------------------------------------------
# Production Deployment
# ------------------------------------------------------------
module "astro_prod" {
  source = "../../../../module/azure/astronomer-cluster"

  enable_cluster        = false # Uses existing cluster
  enable_deployment     = true
  create_workspace      = false
  existing_workspace_id = module.astro_cluster.workspace_id
  cluster_id            = module.astro_cluster.cluster_id

  workspace_name        = "bigdata"
  workspace_description = "Workspace for Azure deployments"
  contact_emails        = ["ramana.satyavolu@alefeducation.com"]

  deployment_name        = "prod"
  deployment_description = "Astronomer Airflow deployment on Azure - Prod"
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
  worker_concurrency = 5
  min_worker_count   = 1
  max_worker_count   = 4

  environment_variables = [
    { key = "AIRFLOW__CORE__LOAD_EXAMPLES", value = "False", is_secret = false },
    { key = "ENVIRONMENT", value = "prod", is_secret = false }
  ]
}
